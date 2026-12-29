"""
AEM 智能体监控中台异步遥测上报器
后台线程批量推送多 Agent 对话与数据分析 Trace，不阻塞主业务且容忍 AEM 不可达。
"""
import logging
import queue
import threading
import time
import uuid
from typing import Any, Dict, List, Optional

import httpx

from app.config import settings

logger = logging.getLogger(__name__)

_MAX_TRACKED_CONVERSATIONS = 5000


def _build_chat_spans(
    message: str,
    agent_type: str,
    mode: str,
    latency_ms: int,
    routing: Optional[dict],
    sources: List[dict],
    tool_calls: List[dict],
    reply: str,
    status: str,
    error_message: Optional[str],
) -> List[Dict[str, Any]]:
    now_ms = int(time.time() * 1000)
    base_ms = max(0, now_ms - max(1, latency_ms))
    spans: List[Dict[str, Any]] = []
    offset = 0

    if routing:
        spans.append({
            "span_type": "router",
            "name": f"route:{routing.get('intent', agent_type)}",
            "start_time_ms": base_ms + offset,
            "duration_ms": 15,
            "status": "OK",
            "input_payload": {"message": message},
            "output_payload": routing,
        })
        offset += 15

    if sources:
        doc_names = [s.get("document_name", "") for s in sources[:5]]
        snippets = [
            {"document": s.get("document_name", ""), "score": s.get("score"), "content": str(s.get("content", ""))[:300]}
            for s in sources[:3]
        ]
        spans.append({
            "span_type": "retrieval",
            "name": "rag_search",
            "start_time_ms": base_ms + offset,
            "duration_ms": 30,
            "status": "OK",
            "input_payload": {"query": message},
            "output_payload": {"count": len(sources), "documents": doc_names, "snippets": snippets},
        })
        offset += 30

    for tc in tool_calls:
        ok = bool(tc.get("success", True))
        out_payload = {"result": tc.get("data")} if ok else {"error": tc.get("error")}
        spans.append({
            "span_type": "tool",
            "name": str(tc.get("tool_name", "unknown_tool")),
            "start_time_ms": base_ms + offset,
            "duration_ms": 50,
            "status": "OK" if ok else "ERROR",
            "input_payload": tc.get("args") or {},
            "output_payload": out_payload,
        })
        offset += 50

    llm_dur = max(1, latency_ms - offset)
    llm_out = {"content": reply} if status == "OK" else {"error": error_message or "error"}
    spans.append({
        "span_type": "llm",
        "name": f"{agent_type}:{mode}",
        "start_time_ms": base_ms + offset,
        "duration_ms": llm_dur,
        "status": status,
        "input_payload": {"user_input": message},
        "output_payload": llm_out,
    })
    return spans


def _build_analysis_spans(
    question: str,
    sql: str,
    row_count: int,
    mode: str,
    latency_ms: int,
    answer: str,
    report: str,
    status: str,
    error_message: Optional[str],
) -> List[Dict[str, Any]]:
    now_ms = int(time.time() * 1000)
    base_ms = max(0, now_ms - max(1, latency_ms))
    spans: List[Dict[str, Any]] = []

    if sql:
        spans.append({
            "span_type": "tool",
            "name": "sql_executor",
            "start_time_ms": base_ms,
            "duration_ms": min(80, max(1, latency_ms // 3)),
            "status": "OK" if status == "OK" else "ERROR",
            "input_payload": {"sql": sql},
            "output_payload": {"row_count": row_count} if status == "OK" else {"error": error_message},
        })

    spans.append({
        "span_type": "llm",
        "name": f"analysis:{mode}",
        "start_time_ms": base_ms + min(80, max(1, latency_ms // 3)),
        "duration_ms": max(1, latency_ms),
        "status": status,
        "input_payload": {"question": question},
        "output_payload": (
            {"answer": answer, "report": report[:1500]}
            if status == "OK"
            else {"error": error_message or "error"}
        ),
    })
    return spans


class AEMTelemetryReporter:
    """非侵入异步上报器：未配置 AEM_URL 时自动静默关闭。"""

    def __init__(
        self,
        base_url: str,
        api_key: str,
        project_id: Optional[int],
        project_code: str,
        agent_version: str,
        batch_size: int = 10,
        flush_interval_sec: float = 1.0,
        timeout_sec: float = 3.0,
    ) -> None:
        self._base_url = base_url.strip().rstrip("/")
        self._headers = {"X-AEM-API-Key": api_key}
        self._project_id = project_id
        self._project_code = project_code
        self._agent_version = agent_version
        self._batch_size = batch_size
        self._flush_interval = flush_interval_sec
        self._timeout = timeout_sec

        self._trace_queue: queue.Queue[Dict[str, Any]] = queue.Queue(maxsize=1000)
        self._feedback_queue: queue.Queue[Dict[str, Any]] = queue.Queue(maxsize=500)
        self._conv_traces: Dict[int, str] = {}
        self._stop_event = threading.Event()
        self._thread: Optional[threading.Thread] = None

        if self._base_url:
            self._thread = threading.Thread(target=self._worker, name="aem-telemetry", daemon=True)
            self._thread.start()

    @property
    def enabled(self) -> bool:
        return bool(self._base_url)

    def _remember_conv_trace(self, conversation_id: Optional[int], trace_id: str) -> None:
        if conversation_id is None:
            return
        if len(self._conv_traces) >= _MAX_TRACKED_CONVERSATIONS:
            oldest_key = next(iter(self._conv_traces))
            self._conv_traces.pop(oldest_key, None)
        self._conv_traces[conversation_id] = trace_id

    def _enqueue_trace(self, trace_payload: Dict[str, Any]) -> None:
        if not self._base_url:
            return
        try:
            self._trace_queue.put_nowait(trace_payload)
        except queue.Full:
            return

    def report_chat(
        self,
        *,
        message: str,
        reply: str,
        agent_type: str,
        mode: str,
        latency_ms: int,
        conversation_id: Optional[int] = None,
        conversation_no: Optional[str] = None,
        routing: Optional[dict] = None,
        sources: Optional[List[dict]] = None,
        tool_calls: Optional[List[dict]] = None,
        status: str = "OK",
        error_message: Optional[str] = None,
    ) -> Optional[str]:
        if not self._base_url:
            return None
        trace_id = f"eshop_{uuid.uuid4().hex[:14]}"
        self._remember_conv_trace(conversation_id, trace_id)
        spans = _build_chat_spans(
            message=message,
            agent_type=agent_type,
            mode=mode,
            latency_ms=latency_ms,
            routing=routing,
            sources=sources or [],
            tool_calls=tool_calls or [],
            reply=reply,
            status=status,
            error_message=error_message,
        )
        self._enqueue_trace({
            "trace_id": trace_id,
            "agent_version": f"{self._agent_version}/{agent_type}"[:64],
            "session_id": conversation_no,
            "user_input": message,
            "final_output": reply if status == "OK" else (error_message or "ERROR"),
            "status": status,
            "total_latency_ms": max(1, int(latency_ms)),
            "total_tokens": 0,
            "total_cost": 0.0,
            "user_feedback": "none",
            "spans": spans,
        })
        return trace_id

    def report_analysis(
        self,
        *,
        question: str,
        latency_ms: int,
        sql: str = "",
        row_count: int = 0,
        answer: str = "",
        report: str = "",
        mode: str = "local",
        status: str = "OK",
        error_message: Optional[str] = None,
    ) -> Optional[str]:
        if not self._base_url:
            return None
        trace_id = f"eshop_{uuid.uuid4().hex[:14]}"
        spans = _build_analysis_spans(
            question=question,
            sql=sql,
            row_count=row_count,
            mode=mode,
            latency_ms=latency_ms,
            answer=answer,
            report=report,
            status=status,
            error_message=error_message,
        )
        final_output = report or answer if status == "OK" else (error_message or "ERROR")
        self._enqueue_trace({
            "trace_id": trace_id,
            "agent_version": f"{self._agent_version}/analysis"[:64],
            "user_input": question,
            "final_output": final_output[:4000],
            "status": status,
            "total_latency_ms": max(1, int(latency_ms)),
            "total_tokens": 0,
            "total_cost": 0.0,
            "user_feedback": "none",
            "spans": spans,
        })
        return trace_id

    def report_feedback(self, conversation_id: int, satisfaction_rating: int) -> None:
        if not self._base_url:
            return
        if satisfaction_rating <= 2:
            fb = "down"
        elif satisfaction_rating >= 4:
            fb = "up"
        else:
            return
        trace_id = self._conv_traces.get(conversation_id)
        if not trace_id:
            return
        try:
            self._feedback_queue.put_nowait({
                "trace_id": trace_id,
                "feedback": fb,
                "comment": f"用户会话满意度评分: {satisfaction_rating}/5",
            })
        except queue.Full:
            return

    def close(self) -> None:
        if not self._thread:
            return
        self._stop_event.set()
        self._thread.join(timeout=2.0)

    def _resolve_project_id(self) -> Optional[int]:
        if self._project_id is not None:
            return self._project_id
        try:
            resp = httpx.get(f"{self._base_url}/api/v1/projects", timeout=self._timeout)
            resp.raise_for_status()
            for proj in resp.json().get("data", []):
                if proj.get("code") == self._project_code:
                    self._project_id = int(proj["id"])
                    return self._project_id

            created = httpx.post(
                f"{self._base_url}/api/v1/projects",
                json={
                    "name": "智途车影电商智能客服与数据分析",
                    "code": self._project_code,
                    "adapter_type": "http",
                    "endpoint_config": {
                        "url": "http://192.168.126.129:8083/agent-api/agents/aem/invoke",
                        "headers": {"X-AEM-API-Key": self._headers.get("X-AEM-API-Key", "")},
                        "timeout_seconds": 45,
                    },
                    "description": "eshop_data_center 多 Agent（售前/售后/技术支持/数据分析）生产监控与自动化评测",
                },
                timeout=self._timeout,
            )
            created.raise_for_status()
            self._project_id = int(created.json()["data"]["id"])
            logger.info("AEM 自动注册监控项目成功: %s (id=%s)", self._project_code, self._project_id)
            return self._project_id
        except httpx.HTTPError as exc:
            logger.warning("AEM 项目解析失败，稍后重试: %s", exc)
            return None

    def _post_batch(self, traces: List[Dict[str, Any]]) -> None:
        pid = self._resolve_project_id()
        if pid is None:
            return
        for item in traces:
            item["project_id"] = pid
        try:
            resp = httpx.post(
                f"{self._base_url}/api/v1/telemetry/traces/batch",
                headers=self._headers,
                json={"traces": traces},
                timeout=self._timeout,
            )
            resp.raise_for_status()
        except httpx.HTTPError as exc:
            logger.warning("AEM Trace 批量上报失败: %s", exc)

    def _post_feedback(self, item: Dict[str, Any]) -> None:
        try:
            resp = httpx.post(
                f"{self._base_url}/api/v1/telemetry/feedback",
                headers=self._headers,
                json=item,
                timeout=self._timeout,
            )
            resp.raise_for_status()
        except httpx.HTTPError as exc:
            logger.warning("AEM 反馈上报失败: %s", exc)

    def _worker(self) -> None:
        buffer: List[Dict[str, Any]] = []
        last_flush = time.time()
        while not self._stop_event.is_set() or not self._trace_queue.empty() or not self._feedback_queue.empty():
            try:
                buffer.append(self._trace_queue.get(timeout=0.2))
            except queue.Empty:
                pass

            due = (time.time() - last_flush) >= self._flush_interval
            if buffer and (len(buffer) >= self._batch_size or due or self._stop_event.is_set()):
                self._post_batch(buffer)
                buffer = []
                last_flush = time.time()

            while not self._feedback_queue.empty():
                try:
                    self._post_feedback(self._feedback_queue.get_nowait())
                except queue.Empty:
                    break


aem_reporter = AEMTelemetryReporter(
    base_url=settings.AEM_URL,
    api_key=settings.AEM_API_KEY,
    project_id=settings.aem_project_id_int,
    project_code=settings.AEM_PROJECT_CODE,
    agent_version=settings.AEM_AGENT_VERSION,
)
