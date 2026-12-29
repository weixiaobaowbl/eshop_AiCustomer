"""
电商数据分析 Agent：
支持 Text-to-SQL（带错误反馈重试 + 本地规则模板兜底）、趋势/相关性统计分析、
ECharts 自动图表配置、结构化 Markdown 报告生成与多轮追问上下文。
"""
from typing import Any, AsyncIterator, Dict, List, Optional, Tuple
from sqlalchemy.orm import Session

from app.core.agent_config import agent_config_store
from app.core.llm_client import llm_client
from app.core.schema_descriptions import SCHEMA_DESCRIPTIONS
from app.tools.analysis_tools import (
    _is_date_column,
    _to_float,
    chart_generator,
    correlation_analyzer,
    report_generator,
    sql_executor,
    trend_analyzer,
)

MAX_SQL_RETRIES = 2


class DataAnalysisAgent:
    """电商数据分析主 Agent"""

    async def analyze(
        self,
        db: Session,
        question: str,
        history: Optional[List[Dict[str, str]]] = None,
    ) -> Dict[str, Any]:
        cfg = agent_config_store.get("analysis")
        if not cfg.get("enabled", True):
            return {
                "success": False,
                "error": f"{cfg['name']} 当前已停用，请在 Agent 管理页面启用后再试",
                "sql": "",
                "mode": "disabled",
            }
        sql_res, sql_mode = await self._generate_and_execute_sql(db, question, history or [])
        if not sql_res["success"]:
            return {
                "success": False,
                "error": sql_res.get("error") or "SQL 查询执行失败",
                "sql": sql_res.get("sql", ""),
                "mode": sql_mode,
            }

        data = sql_res["data"]
        trend, correlation, chart = self._run_analytics(question, data)
        report, report_mode = await report_generator.generate(
            question=question,
            sql=sql_res["sql"],
            data=data,
            trend=trend,
            correlation=correlation,
        )

        return {
            "success": True,
            "answer": self._build_short_answer(question, data, trend, correlation),
            "sql": sql_res["sql"],
            "columns": sql_res["columns"],
            "data": data,
            "row_count": sql_res["row_count"],
            "chart": chart,
            "trend": trend if trend and trend.get("success") else None,
            "correlation": correlation if correlation and correlation.get("success") else None,
            "report": report,
            "mode": "llm" if (sql_mode == "llm" or report_mode == "llm") else "local",
        }

    async def analyze_stream(
        self,
        db: Session,
        question: str,
        history: Optional[List[Dict[str, str]]] = None,
    ) -> AsyncIterator[dict]:
        """SSE 流式分析：分阶段推送进度、查询结果与图表，再流式输出 Markdown 分析报告"""
        cfg = agent_config_store.get("analysis")
        if not cfg.get("enabled", True):
            yield {"event": "error", "data": {"message": f"{cfg['name']} 当前已停用，请在 Agent 管理页面启用后再试"}}
            return
        yield {"event": "progress", "data": {"step": "sql", "message": "正在理解问题并生成 SQL 查询..."}}
        sql_res, sql_mode = await self._generate_and_execute_sql(db, question, history or [])
        if not sql_res["success"]:
            yield {"event": "error", "data": {"message": sql_res.get("error") or "SQL 查询执行失败"}}
            return

        data = sql_res["data"]
        yield {"event": "progress", "data": {"step": "analytics", "message": f"查询完成（{len(data)} 条记录），正在生成统计洞察与图表..."}}
        trend, correlation, chart = self._run_analytics(question, data)
        short_answer = self._build_short_answer(question, data, trend, correlation)

        yield {
            "event": "payload",
            "data": {
                "answer": short_answer,
                "sql": sql_res["sql"],
                "columns": sql_res["columns"],
                "data": data,
                "row_count": sql_res["row_count"],
                "chart": chart,
                "trend": trend if trend and trend.get("success") else None,
                "correlation": correlation if correlation and correlation.get("success") else None,
            },
        }

        yield {"event": "progress", "data": {"step": "report", "message": "正在生成分析报告..."}}
        report_text = ""
        report_mode = "local"

        if llm_client.is_configured and data:
            try:
                prompt = report_generator.build_prompt(question, sql_res["sql"], data, trend, correlation)
                async for piece in llm_client.stream_chat(
                    [
                        {"role": "system", "content": cfg.get("system_prompt") or "你是严谨的电商数据分析师。"},
                        {"role": "user", "content": prompt},
                    ],
                    temperature=float(cfg.get("temperature", 0.2)),
                    max_tokens=int(cfg.get("max_tokens", 1200)),
                ):
                    report_text += piece
                    yield {"event": "delta", "data": {"text": piece}}
                if report_text.strip():
                    report_mode = "llm"
            except Exception as exc:
                print(f"[WARN] Analysis stream report failed: {exc}")

        if not report_text.strip():
            report_text = report_generator.build_local_report(question, data, trend, correlation)
            yield {"event": "delta", "data": {"text": report_text}}

        yield {
            "event": "result",
            "data": {
                "success": True,
                "answer": short_answer,
                "sql": sql_res["sql"],
                "columns": sql_res["columns"],
                "data": data,
                "row_count": sql_res["row_count"],
                "chart": chart,
                "trend": trend if trend and trend.get("success") else None,
                "correlation": correlation if correlation and correlation.get("success") else None,
                "report": report_text.strip(),
                "mode": "llm" if (sql_mode == "llm" or report_mode == "llm") else "local",
            },
        }

    async def _generate_and_execute_sql(
        self,
        db: Session,
        question: str,
        history: List[Dict[str, str]],
    ) -> Tuple[Dict[str, Any], str]:
        if llm_client.is_configured:
            last_error = ""
            for _ in range(MAX_SQL_RETRIES + 1):
                sql = await self._llm_text_to_sql(question, history, last_error)
                if not sql:
                    break
                res = sql_executor.execute(db, sql)
                if res["success"]:
                    return res, "llm"
                last_error = res["error"] or "SQL 执行失败"

        fallback_sql = self._match_local_sql(question)
        return sql_executor.execute(db, fallback_sql), "local"

    async def _llm_text_to_sql(
        self,
        question: str,
        history: List[Dict[str, str]],
        previous_error: str = "",
    ) -> Optional[str]:
        messages = [
            {
                "role": "system",
                "content": (
                    "你是精通电商 MySQL/SQLite 的 Text-to-SQL 专家。"
                    "只输出一条可直接执行的只读 SELECT SQL 语句，不要解释文字、不要 Markdown 以外多余内容。"
                    "严格使用提供的真实表名和字段名，禁止查询 users.password_hash，务必为聚合列起简洁清晰的英文或中文别名。"
                    f"\n\n{SCHEMA_DESCRIPTIONS}"
                ),
            }
        ]
        for turn in history[-6:]:
            messages.append({"role": turn.get("role", "user"), "content": turn.get("content", "")[:500]})

        user_content = f"问题：{question}"
        if previous_error:
            user_content += f"\n上一次生成的 SQL 执行报错：{previous_error}\n请修正并只输出正确 SQL。"
        messages.append({"role": "user", "content": user_content})

        return await llm_client.chat(messages, temperature=0.0, max_tokens=600)

    def _match_local_sql(self, question: str) -> str:
        """离线 / LLM 不可用时的规则模板 SQL，覆盖核心电商运营分析场景"""
        q = question.lower()
        if any(k in q for k in ("趋势", "每日", "按天", "变化", "走势", "近期", "30天")):
            return (
                "SELECT DATE(created_at) AS order_date, COUNT(*) AS order_count, "
                "ROUND(SUM(total_amount), 2) AS total_sales "
                "FROM orders WHERE status NOT IN ('cancelled', 'pending_payment') "
                "GROUP BY DATE(created_at) ORDER BY order_date ASC LIMIT 90"
            )
        if any(k in q for k in ("相关", "散点", "价格和销量", "价格与销量")):
            return (
                "SELECT p.name AS product_name, p.price AS price, "
                "COALESCE(SUM(oi.quantity), 0) AS total_quantity, "
                "ROUND(COALESCE(SUM(oi.subtotal), 0), 2) AS total_sales "
                "FROM products p LEFT JOIN order_items oi ON p.id = oi.product_id "
                "GROUP BY p.id, p.name, p.price ORDER BY total_sales DESC LIMIT 50"
            )
        if any(k in q for k in ("分类", "品类", "类别")):
            return (
                "SELECT COALESCE(c.name, '未分类') AS category_name, "
                "COALESCE(SUM(oi.quantity), 0) AS total_quantity, "
                "ROUND(COALESCE(SUM(oi.subtotal), 0), 2) AS total_sales "
                "FROM products p LEFT JOIN categories c ON p.category_id = c.id "
                "LEFT JOIN order_items oi ON p.id = oi.product_id "
                "GROUP BY c.id, c.name ORDER BY total_sales DESC LIMIT 20"
            )
        if any(k in q for k in ("支付方式", "微信", "支付宝", "付款方式")):
            return (
                "SELECT payment_method, COUNT(*) AS payment_count, "
                "ROUND(SUM(amount), 2) AS total_amount "
                "FROM payments WHERE status IN ('success', 'refunded') "
                "GROUP BY payment_method ORDER BY total_amount DESC LIMIT 10"
            )
        if any(k in q for k in ("售后", "退货", "退款", "换货")):
            return (
                "SELECT reason, COUNT(*) AS apply_count, "
                "ROUND(SUM(refund_amount), 2) AS total_refund "
                "FROM after_sales GROUP BY reason ORDER BY apply_count DESC LIMIT 15"
            )
        if any(k in q for k in ("搜索", "热搜", "关键词")):
            return (
                "SELECT search_keyword, COUNT(*) AS search_count, "
                "ROUND(AVG(search_results_count), 1) AS avg_results "
                "FROM user_search_history GROUP BY search_keyword ORDER BY search_count DESC LIMIT 10"
            )
        if any(k in q for k in ("订单状态", "状态分布")):
            return (
                "SELECT status, COUNT(*) AS order_count, "
                "ROUND(SUM(total_amount), 2) AS total_amount "
                "FROM orders GROUP BY status ORDER BY order_count DESC LIMIT 10"
            )
        if any(k in q for k in ("城市", "省份", "地区", "区域")):
            return (
                "SELECT COALESCE(a.city, a.province, '未知地区') AS region, "
                "COUNT(DISTINCT o.id) AS order_count, "
                "ROUND(COALESCE(SUM(o.total_amount), 0), 2) AS total_sales "
                "FROM orders o LEFT JOIN addresses a ON o.user_id = a.user_id AND a.is_default = 1 "
                "GROUP BY region ORDER BY total_sales DESC LIMIT 15"
            )
        if any(k in q for k in ("客服", "满意度", "agent")):
            return (
                "SELECT agent_type, COUNT(*) AS conversation_count, "
                "ROUND(AVG(satisfaction_rating), 2) AS avg_rating "
                "FROM customer_conversations GROUP BY agent_type ORDER BY conversation_count DESC LIMIT 10"
            )
        # 默认：热销商品销售额 TOP 10
        return (
            "SELECT oi.product_name AS product_name, SUM(oi.quantity) AS total_quantity, "
            "ROUND(SUM(oi.subtotal), 2) AS total_sales "
            "FROM order_items oi JOIN orders o ON oi.order_id = o.id "
            "WHERE o.status NOT IN ('cancelled', 'pending_payment') "
            "GROUP BY oi.product_id, oi.product_name ORDER BY total_sales DESC LIMIT 10"
        )

    def _run_analytics(
        self,
        question: str,
        data: List[dict],
    ) -> Tuple[Optional[dict], Optional[dict], Optional[dict]]:
        if not data:
            return None, None, None

        cols = list(data[0].keys())
        date_cols = [c for c in cols if _is_date_column(c, data)]
        numeric_cols = [
            c for c in cols
            if c.lower() != "id" and not c.lower().endswith("_id")
            and all(_to_float(r.get(c)) is not None for r in data)
        ]

        trend = None
        if date_cols and numeric_cols and len(data) >= 2:
            preferred = [c for c in numeric_cols if any(k in c.lower() for k in ("sales", "amount", "revenue", "count"))]
            val_col = preferred[0] if preferred else numeric_cols[0]
            trend = trend_analyzer.analyze(data, date_col=date_cols[0], value_col=val_col)

        correlation = None
        if len(numeric_cols) >= 2 and len(data) >= 3:
            if any(k in question for k in ("相关", "关系", "影响", "散点")) or len(numeric_cols) >= 2:
                correlation = correlation_analyzer.analyze(data, columns=numeric_cols)

        chart = chart_generator.generate(data, question=question)
        return trend, correlation, chart

    def _build_short_answer(
        self,
        question: str,
        data: List[dict],
        trend: Optional[dict],
        correlation: Optional[dict],
    ) -> str:
        if not data:
            return f"已完成查询，但未找到与“{question}”匹配的数据记录。"
        parts = [f"已完成分析，共查询到 {len(data)} 条结果。"]
        if trend and trend.get("success"):
            parts.append(trend["trend_description"] + "。")
        if correlation and correlation.get("success") and correlation.get("strong_correlations"):
            parts.append(correlation["interpretation"] + "。")
        return "".join(parts)


analysis_agent = DataAnalysisAgent()
