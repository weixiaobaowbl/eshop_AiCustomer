"""
FastAPI 端到端接口测试：
覆盖 ChromaDB 知识库 API、LangGraph 路由、多 Agent 协作、SSE 流式输出、
LangChain StructuredTool 绑定、Agent 动态配置与单测、监控面板与 CSV 报表导出
"""
from datetime import datetime, timedelta, timezone
import json
from pathlib import Path
import jwt
import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from app.config import settings
from app.core.agent_config import agent_config_store
from app.core.rag_engine import rag_engine
from app.core.tool_registry import tool_registry
from app.database import Base, get_db
from app.main import app


def _make_token(user_id: int = 1, username: str = "test_user") -> str:
    payload = {
        "sub": username,
        "user_id": user_id,
        "exp": datetime.now(timezone.utc) + timedelta(hours=1),
    }
    return jwt.encode(payload, settings.SECRET_KEY, algorithm=settings.ALGORITHM)


@pytest.fixture()
def client(tmp_path: Path):
    db_path = tmp_path / "test_agent.db"
    test_engine = create_engine(f"sqlite:///{db_path}", connect_args={"check_same_thread": False})
    TestingSession = sessionmaker(autocommit=False, autoflush=False, bind=test_engine)
    Base.metadata.create_all(bind=test_engine)

    def override_get_db():
        db = TestingSession()
        try:
            yield db
        finally:
            db.close()

    app.dependency_overrides[get_db] = override_get_db
    rag_engine.load_all_documents()

    with TestClient(app) as c:
        yield c

    app.dependency_overrides.clear()


def test_knowledge_endpoints_end_to_end(client: TestClient):
    resp = client.get("/api/knowledge/")
    assert resp.status_code == 200
    assert len(resp.json()["data"]) >= 3

    stats = client.get("/api/knowledge/stats").json()["data"]
    assert stats["vector_store"] == "chromadb"
    assert stats["total_chunks_db"] > 0

    search_resp = client.post(
        "/api/knowledge/search",
        params={"query": "设备报错 code 123 怎么解决", "knowledge_base_id": "technical", "threshold": 0.2},
    )
    assert search_resp.status_code == 200
    results = search_resp.json()["data"]
    assert len(results) >= 1
    assert "123" in results[0]["content"]

    ask_resp = client.post(
        "/api/knowledge/ask",
        json={"query": "iPhone 15 Pro 电池容量是多少？", "knowledge_base_id": "product", "threshold": 0.2},
    )
    assert ask_resp.status_code == 200
    data = ask_resp.json()["data"]
    assert "3274mAh" in data["answer"]
    assert len(data["sources"]) >= 1

    upload_resp = client.post(
        "/api/knowledge/product/documents/upload",
        files=[("files", ("pytest_temp.md", "# 临时测试\n支持无线充电。".encode("utf-8"), "text/markdown"))],
    )
    assert upload_resp.status_code == 200
    assert len(upload_resp.json()["data"]["uploaded"]) == 1

    del_resp = client.delete("/api/knowledge/product/documents/pytest_temp.md")
    assert del_resp.status_code == 200


def test_agent_routing_tools_and_multiturn_memory(client: TestClient):
    headers = {"Authorization": f"Bearer {_make_token(user_id=7, username='user7')}"}

    for text, expected in [
        ("推荐一款适合学生的笔记本电脑", "presales"),
        ("我的订单 ORD202401010001 什么时候发货？", "aftersales"),
        ("设备报错 code 123 怎么办", "techsupport"),
        ("请帮我转人工客服", "handoff"),
    ]:
        r = client.post("/api/agents/intent", json={"message": text})
        assert r.status_code == 200
        assert r.json()["data"]["intent"] == expected

    # 验证 LangChain StructuredTool 构建（供原生 Function Calling 使用）
    lc_tools = tool_registry.build_langchain_tools(["search_products", "query_logistics", "diagnose_fault"], token=None)
    assert [t.name for t in lc_tools] == ["search_products", "query_logistics", "diagnose_fault"]

    orig_search = tool_registry.get("search_products").handler
    orig_query_orders = tool_registry.get("query_orders").handler

    async def fake_search_products(token=None, query=None, **kwargs):
        return {
            "items": [{"id": 20, "name": "iPhone 15 Pro", "price": 7999.0, "stock": 100, "description": "A17 Pro 芯片"}],
            "total": 1,
        }

    async def fake_query_orders(token=None, order_no=None, **kwargs):
        return {
            "items": [{"id": 101, "order_no": order_no or "ORD202401010001", "total_amount": 7999.0, "status": "paid"}],
            "total": 1,
            "matched_order_no": order_no,
        }

    tool_registry.get("search_products").handler = fake_search_products
    tool_registry.get("query_orders").handler = fake_query_orders
    try:
        chat1 = client.post(
            "/api/agents/chat",
            headers=headers,
            json={"message": "iPhone 15 Pro 多少钱，电池容量怎么样？"},
        )
        assert chat1.status_code == 200
        d1 = chat1.json()["data"]
        assert d1["agent_type"] == "presales"
        assert any(t["tool_name"] == "search_products" and t["success"] for t in d1["tool_calls"])
        assert "7999" in d1["reply"]
        conv_id = d1["conversation_id"]

        chat2 = client.post(
            "/api/agents/chat",
            headers=headers,
            json={"conversation_id": conv_id, "message": "帮我查一下订单 ORD202401010001 什么时候发货"},
        )
        assert chat2.status_code == 200
        d2 = chat2.json()["data"]
        assert d2["agent_type"] == "aftersales"
        assert "ORD202401010001" in d2["reply"]

        chat3 = client.post(
            "/api/agents/chat",
            headers=headers,
            json={"conversation_id": conv_id, "message": "怎么退货流程是什么？"},
        )
        assert chat3.status_code == 200
        d3 = chat3.json()["data"]
        assert d3["agent_type"] == "aftersales"
        assert len(d3["sources"]) >= 1

        detail = client.get(f"/api/conversations/{conv_id}", headers=headers)
        assert detail.status_code == 200
        assert len(detail.json()["data"]["messages"]) == 6

        rate = client.put(f"/api/conversations/{conv_id}", headers=headers, json={"satisfaction_rating": 5})
        assert rate.status_code == 200
        assert rate.json()["data"]["satisfaction_rating"] == 5

        delete_resp = client.delete(f"/api/conversations/{conv_id}", headers=headers)
        assert delete_resp.status_code == 200
    finally:
        tool_registry.get("search_products").handler = orig_search
        tool_registry.get("query_orders").handler = orig_query_orders


def test_sse_streaming_chat_and_techsupport_tool(client: TestClient):
    headers = {"Authorization": f"Bearer {_make_token(user_id=8, username='user8')}"}

    events = []
    with client.stream(
        "POST",
        "/api/agents/chat/stream",
        headers=headers,
        json={"message": "我的扫地机器人报错 code 123 怎么解决？"},
    ) as resp:
        assert resp.status_code == 200
        assert "text/event-stream" in resp.headers["content-type"]
        raw_text = "".join(resp.iter_text())

    for block in raw_text.strip().split("\n\n"):
        evt_name = ""
        evt_data = ""
        for line in block.split("\n"):
            if line.startswith("event:"):
                evt_name = line[6:].strip()
            elif line.startswith("data:"):
                evt_data = line[5:].strip()
        if evt_name and evt_data:
            events.append((evt_name, json.loads(evt_data)))

    names = [e[0] for e in events]
    assert "meta" in names
    assert "sources" in names
    assert "tool_calls" in names
    assert "delta" in names
    assert "done" in names

    streamed_text = "".join(data["text"] for name, data in events if name == "delta")
    assert "123" in streamed_text
    assert "传感器" in streamed_text

    done_payload = [data for name, data in events if name == "done"][0]
    assert done_payload["agent_type"] == "techsupport"


def test_agent_config_update_single_test_and_monitor(client: TestClient):
    # 1. 列出工具与 Agent 配置
    tools_resp = client.get("/api/agents/tools")
    assert tools_resp.status_code == 200
    tool_names = {t["name"] for t in tools_resp.json()["data"]}
    assert {"search_products", "query_logistics", "apply_after_sale", "diagnose_fault"}.issubset(tool_names)

    # 2. 更新配置实时生效并恢复默认
    upd = client.put(
        "/api/agents/techsupport",
        json={"temperature": 0.6, "max_tokens": 2048, "top_k": 4},
    )
    assert upd.status_code == 200
    assert upd.json()["data"]["temperature"] == 0.6
    assert upd.json()["data"]["max_tokens"] == 2048

    # 3. 单 Agent 调试接口
    tested = client.post("/api/agents/techsupport/test", json={"message": "报错 code 123"})
    assert tested.status_code == 200
    test_data = tested.json()["data"]
    assert test_data["agent_type"] == "techsupport"
    assert "latency_ms" in test_data
    assert any(c["tool_name"] == "diagnose_fault" for c in test_data["tool_calls"])

    # 恢复默认配置
    rst = client.post("/api/agents/techsupport/reset")
    assert rst.status_code == 200
    assert agent_config_store.get("techsupport")["temperature"] == 0.2

    # 4. 监控概览、分页日志与 CSV 报表导出
    ov = client.get("/api/monitor/overview")
    assert ov.status_code == 200
    ov_data = ov.json()["data"]
    assert ov_data["total_api_calls"] >= 1
    assert ov_data["knowledge"]["vector_store"] == "chromadb"

    logs = client.get("/api/monitor/logs", params={"log_type": "test", "page": 1, "page_size": 10})
    assert logs.status_code == 200
    assert logs.json()["data"]["total"] >= 1

    csv_resp = client.get("/api/monitor/export")
    assert csv_resp.status_code == 200
    assert "text/csv" in csv_resp.headers["content-type"]
    assert "接口" in csv_resp.text
