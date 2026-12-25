"""
电商数据分析 Agent 核心工具集：
1. SQLExecutor：只读 SQL 安全校验与执行（禁止写操作/多语句/敏感列，强制 LIMIT）
2. TrendAnalyzer：时间序列增长率、7 日滚动平均与趋势判断
3. CorrelationAnalyzer：皮尔逊相关系数矩阵与强相关变量识别
4. ChartGenerator：根据问题语义与数据特征自动生成 ECharts 配置
5. ReportGenerator：基于 LLM 或离线模板生成结构化 Markdown 分析报告
"""
from datetime import date, datetime
from decimal import Decimal
import re
from typing import Any, Dict, List, Optional, Tuple
import numpy as np
from sqlalchemy import text
from sqlalchemy.orm import Session

from app.core.llm_client import llm_client

_FORBIDDEN_SQL_RE = re.compile(
    r"\b(DROP|DELETE|UPDATE|INSERT|ALTER|TRUNCATE|CREATE|GRANT|REVOKE|REPLACE|CALL|EXEC|EXECUTE|INTO\s+OUTFILE|LOAD_FILE|SLEEP|BENCHMARK)\b",
    re.IGNORECASE,
)
_SENSITIVE_COL_RE = re.compile(r"\bpassword_hash\b", re.IGNORECASE)
_LIMIT_RE = re.compile(r"\bLIMIT\s+\d+", re.IGNORECASE)
_CODE_FENCE_RE = re.compile(r"```(?:sql)?\s*([\s\S]*?)```", re.IGNORECASE)


def _serialize_value(value: Any) -> Any:
    if isinstance(value, Decimal):
        return round(float(value), 2)
    if isinstance(value, (datetime, date)):
        return value.isoformat(sep=" ") if isinstance(value, datetime) else value.isoformat()
    return value


def _to_float(value: Any) -> Optional[float]:
    if isinstance(value, bool) or value is None:
        return None
    if isinstance(value, (int, float, Decimal)):
        return float(value)
    try:
        return float(str(value))
    except (ValueError, TypeError):
        return None


def _is_date_column(col_name: str, rows: List[dict]) -> bool:
    lowered = col_name.lower()
    if any(k in lowered for k in ("date", "day", "month", "time", "created_at")):
        return True
    sample = str(rows[0].get(col_name, "")) if rows else ""
    return bool(re.match(r"^\d{4}-\d{2}(-\d{2})?", sample))


class SQLExecutor:
    """只读 SQL 校验与执行器"""

    def clean_sql(self, raw_sql: str) -> str:
        match = _CODE_FENCE_RE.search(raw_sql)
        sql = match.group(1) if match else raw_sql
        return sql.strip()

    def validate_sql(self, sql: str) -> Tuple[bool, str]:
        cleaned = self.clean_sql(sql)
        if not cleaned:
            return False, "SQL 语句不能为空"

        # 去掉末尾单个分号，若中间仍存在分号则视为多语句注入并拒绝
        normalized = cleaned.rstrip(";").strip()
        if ";" in normalized:
            return False, "禁止执行多条 SQL 语句"

        upper = normalized.upper()
        if not (upper.startswith("SELECT") or upper.startswith("WITH")):
            return False, "仅允许执行 SELECT 只读查询"

        forbidden = _FORBIDDEN_SQL_RE.search(normalized)
        if forbidden:
            return False, f"禁止执行危险 SQL 关键字: {forbidden.group(1).upper()}"

        if _SENSITIVE_COL_RE.search(normalized):
            return False, "禁止查询敏感字段 password_hash"

        if not _LIMIT_RE.search(normalized):
            normalized = f"{normalized} LIMIT 1000"

        return True, normalized

    def execute(self, db: Session, sql: str) -> Dict[str, Any]:
        is_valid, checked = self.validate_sql(sql)
        if not is_valid:
            return {"success": False, "sql": sql, "columns": [], "data": [], "row_count": 0, "error": checked}

        try:
            result = db.execute(text(checked))
            columns = list(result.keys())
            raw_rows = result.fetchall()
            data = [
                {col: _serialize_value(row[idx]) for idx, col in enumerate(columns)}
                for row in raw_rows
            ]
            return {
                "success": True,
                "sql": checked,
                "columns": columns,
                "data": data,
                "row_count": len(data),
                "error": None,
            }
        except Exception as exc:
            return {"success": False, "sql": checked, "columns": [], "data": [], "row_count": 0, "error": str(exc)}


class TrendAnalyzer:
    """时间序列趋势分析器"""

    def analyze(self, data: List[dict], date_col: str, value_col: str) -> Dict[str, Any]:
        if len(data) < 2:
            return {"success": False, "error": "数据点不足，无法进行趋势分析"}

        sorted_rows = sorted(data, key=lambda r: str(r.get(date_col, "")))
        values = [_to_float(r.get(value_col)) for r in sorted_rows]
        if any(v is None for v in values):
            return {"success": False, "error": f"列 {value_col} 包含非数值数据"}

        arr = np.array(values, dtype=np.float64)
        growth_rates: List[Optional[float]] = [None]
        for idx in range(1, len(arr)):
            prev = arr[idx - 1]
            growth_rates.append(round(((arr[idx] - prev) / prev) * 100, 2) if prev != 0 else 0.0)

        rolling_7d = [
            round(float(np.mean(arr[max(0, i - 6) : i + 1])), 2)
            for i in range(len(arr))
        ]
        valid_rates = [r for r in growth_rates if r is not None]
        avg_growth = round(float(np.mean(valid_rates)), 2) if valid_rates else 0.0

        if avg_growth > 5:
            direction, desc = "上升", f"整体呈上升趋势，平均环比增长率 {avg_growth:.2f}%"
        elif avg_growth < -5:
            direction, desc = "下降", f"整体呈下降趋势，平均环比下降率 {abs(avg_growth):.2f}%"
        else:
            direction, desc = "平稳", f"整体走势平稳，平均环比变化率 {avg_growth:.2f}%"

        enriched = []
        for idx, row in enumerate(sorted_rows):
            enriched.append({
                **row,
                "growth_rate": growth_rates[idx],
                "rolling_avg_7d": rolling_7d[idx],
            })

        return {
            "success": True,
            "date_col": date_col,
            "value_col": value_col,
            "trend_direction": direction,
            "trend_description": desc,
            "avg_growth_rate": avg_growth,
            "summary": {
                "total": round(float(np.sum(arr)), 2),
                "mean": round(float(np.mean(arr)), 2),
                "max": round(float(np.max(arr)), 2),
                "min": round(float(np.min(arr)), 2),
                "std": round(float(np.std(arr)), 2),
            },
            "series": enriched,
        }


class CorrelationAnalyzer:
    """皮尔逊相关性分析器"""

    def analyze(self, data: List[dict], columns: Optional[List[str]] = None) -> Dict[str, Any]:
        if len(data) < 3:
            return {"success": False, "error": "样本行数不足，至少需要 3 条数据"}

        candidate_cols = columns or list(data[0].keys())
        numeric_series: Dict[str, List[float]] = {}
        for col in candidate_cols:
            if col.lower() == "id" or col.lower().endswith("_id"):
                continue
            vals = [_to_float(row.get(col)) for row in data]
            if all(v is not None for v in vals) and np.std(vals) > 0:
                numeric_series[col] = vals  # type: ignore[assignment]

        cols = list(numeric_series.keys())
        if len(cols) < 2:
            return {"success": False, "error": "缺少足够的数值变量列"}

        matrix_input = np.array([numeric_series[c] for c in cols], dtype=np.float64)
        corr = np.corrcoef(matrix_input)

        corr_matrix: Dict[str, Dict[str, float]] = {}
        strong_pairs: List[dict] = []
        for i, col_i in enumerate(cols):
            corr_matrix[col_i] = {}
            for j, col_j in enumerate(cols):
                r_val = round(float(corr[i, j]), 3)
                corr_matrix[col_i][col_j] = r_val
                if j > i and abs(r_val) > 0.7:
                    strong_pairs.append({
                        "var1": col_i,
                        "var2": col_j,
                        "correlation": r_val,
                        "strength": "强正相关" if r_val > 0 else "强负相关",
                    })

        strong_pairs.sort(key=lambda item: abs(item["correlation"]), reverse=True)
        interpretation = (
            "；".join(f"{p['var1']} 与 {p['var2']} 呈{p['strength']}（r={p['correlation']}）" for p in strong_pairs[:3])
            if strong_pairs
            else "未发现强相关变量对（|r| > 0.7）"
        )
        return {
            "success": True,
            "columns": cols,
            "correlation_matrix": corr_matrix,
            "strong_correlations": strong_pairs,
            "interpretation": interpretation,
        }


class ChartGenerator:
    """ECharts 图表配置生成器"""

    def generate(
        self,
        data: List[dict],
        question: str = "",
        chart_type: Optional[str] = None,
        x_col: Optional[str] = None,
        y_col: Optional[str] = None,
    ) -> Optional[Dict[str, Any]]:
        if not data:
            return None

        resolved_type = chart_type or self._infer_chart_type(data, question)
        resolved_x, resolved_y = self._pick_axes(data, resolved_type, x_col, y_col)
        if not resolved_x or not resolved_y:
            return None

        builders = {
            "line": self._build_line_option,
            "bar": self._build_bar_option,
            "pie": self._build_pie_option,
            "scatter": self._build_scatter_option,
        }
        builder = builders.get(resolved_type, self._build_bar_option)
        return {
            "chart_type": resolved_type,
            "x_col": resolved_x,
            "y_col": resolved_y,
            "option": builder(data, resolved_x, resolved_y),
        }

    def _infer_chart_type(self, data: List[dict], question: str) -> str:
        q = question.lower()
        if any(k in q for k in ("相关", "关系", "散点", "影响")):
            return "scatter"
        if any(k in q for k in ("占比", "比例", "分布", "构成", "份额")):
            return "pie"
        if any(k in q for k in ("趋势", "变化", "走势", "增长", "每日", "按天", "按月", "近30天", "近期")):
            return "line"
        cols = list(data[0].keys())
        if any(_is_date_column(c, data) for c in cols):
            return "line"
        return "bar"

    def _pick_axes(
        self,
        data: List[dict],
        chart_type: str,
        x_col: Optional[str],
        y_col: Optional[str],
    ) -> Tuple[Optional[str], Optional[str]]:
        cols = list(data[0].keys())
        numeric_cols = [
            c for c in cols
            if c.lower() != "id" and not c.lower().endswith("_id")
            and all(_to_float(row.get(c)) is not None for row in data)
        ]
        label_cols = [c for c in cols if c not in numeric_cols]

        if chart_type == "scatter":
            if len(numeric_cols) >= 2:
                return x_col or numeric_cols[0], y_col or numeric_cols[1]
            return None, None

        resolved_x = x_col or (label_cols[0] if label_cols else cols[0])
        if y_col:
            resolved_y = y_col
        else:
            # 优先挑选金额/销量/数量类核心指标
            preferred = [c for c in numeric_cols if any(k in c.lower() for k in ("sales", "amount", "revenue", "count", "quantity"))]
            resolved_y = (preferred[0] if preferred else (numeric_cols[0] if numeric_cols else None))
        return resolved_x, resolved_y

    def _build_line_option(self, data: List[dict], x_col: str, y_col: str) -> dict:
        return {
            "title": {"text": f"{y_col} 趋势分析", "left": "center"},
            "tooltip": {"trigger": "axis"},
            "grid": {"left": "6%", "right": "4%", "bottom": "12%", "containLabel": True},
            "xAxis": {"type": "category", "data": [str(r.get(x_col, "")) for r in data]},
            "yAxis": {"type": "value", "name": y_col},
            "series": [{"name": y_col, "type": "line", "smooth": True, "areaStyle": {"opacity": 0.15}, "data": [_to_float(r.get(y_col)) or 0 for r in data]}],
        }

    def _build_bar_option(self, data: List[dict], x_col: str, y_col: str) -> dict:
        return {
            "title": {"text": f"{y_col} 对比分析", "left": "center"},
            "tooltip": {"trigger": "axis"},
            "grid": {"left": "6%", "right": "4%", "bottom": "16%", "containLabel": True},
            "xAxis": {
                "type": "category",
                "data": [str(r.get(x_col, "")) for r in data],
                "axisLabel": {"interval": 0, "rotate": 25 if len(data) > 6 else 0},
            },
            "yAxis": {"type": "value", "name": y_col},
            "series": [{"name": y_col, "type": "bar", "barMaxWidth": 42, "data": [_to_float(r.get(y_col)) or 0 for r in data]}],
        }

    def _build_pie_option(self, data: List[dict], x_col: str, y_col: str) -> dict:
        pie_data = [{"name": str(r.get(x_col, "未知")), "value": _to_float(r.get(y_col)) or 0} for r in data[:12]]
        return {
            "title": {"text": f"{y_col} 占比分布", "left": "center"},
            "tooltip": {"trigger": "item", "formatter": "{b}: {c} ({d}%)"},
            "legend": {"bottom": 0, "type": "scroll"},
            "series": [{"name": y_col, "type": "pie", "radius": ["38%", "66%"], "data": pie_data}],
        }

    def _build_scatter_option(self, data: List[dict], x_col: str, y_col: str) -> dict:
        points = [[_to_float(r.get(x_col)) or 0, _to_float(r.get(y_col)) or 0] for r in data]
        return {
            "title": {"text": f"{x_col} vs {y_col} 相关性分析", "left": "center"},
            "tooltip": {"trigger": "item"},
            "grid": {"left": "8%", "right": "6%", "bottom": "12%", "containLabel": True},
            "xAxis": {"type": "value", "name": x_col},
            "yAxis": {"type": "value", "name": y_col},
            "series": [{"type": "scatter", "symbolSize": 10, "data": points}],
        }


class ReportGenerator:
    """Markdown 数据分析报告生成器（支持 LLM 生成与本地模板兜底）"""

    def build_prompt(
        self,
        question: str,
        sql: str,
        data: List[dict],
        trend: Optional[dict],
        correlation: Optional[dict],
    ) -> str:
        sample_rows = data[:15]
        return (
            "你是一位资深电商数据分析师。请严格基于以下真实查询结果生成结构化 Markdown 分析报告，禁止编造未出现的数据。\n\n"
            f"【分析问题】{question}\n"
            f"【执行 SQL】{sql}\n"
            f"【返回记录数】{len(data)} 条（前 15 条样本）：{sample_rows}\n"
            f"【趋势分析】{trend.get('trend_description') if trend and trend.get('success') else '无'}\n"
            f"【统计摘要】{trend.get('summary') if trend and trend.get('success') else '无'}\n"
            f"【相关性分析】{correlation.get('interpretation') if correlation and correlation.get('success') else '无'}\n\n"
            "请按以下四节输出简洁专业的 Markdown 报告：\n"
            "### 核心发现\n### 数据洞察\n### 业务建议\n### 总结"
        )

    async def generate(
        self,
        question: str,
        sql: str,
        data: List[dict],
        trend: Optional[dict] = None,
        correlation: Optional[dict] = None,
    ) -> Tuple[str, str]:
        if llm_client.is_configured and data:
            prompt = self.build_prompt(question, sql, data, trend, correlation)
            llm_report = await llm_client.chat(
                [{"role": "system", "content": "你是严谨的电商数据分析师。"}, {"role": "user", "content": prompt}],
                temperature=0.3,
                max_tokens=1200,
            )
            if llm_report:
                return llm_report, "llm"

        return self.build_local_report(question, data, trend, correlation), "local"

    def build_local_report(
        self,
        question: str,
        data: List[dict],
        trend: Optional[dict],
        correlation: Optional[dict],
    ) -> str:
        if not data:
            return f"### 核心发现\n- 针对“{question}”暂未查询到匹配的业务数据。\n\n### 业务建议\n- 请检查筛选条件或时间范围后重试。"

        cols = list(data[0].keys())
        top_row = data[0]
        findings = [f"共查询到 **{len(data)}** 条汇总结果，包含字段：`{', '.join(cols)}`。"]
        findings.append("排名首条记录：" + "，".join(f"{k}=**{v}**" for k, v in list(top_row.items())[:4]) + "。")

        if trend and trend.get("success"):
            s = trend["summary"]
            findings.append(
                f"趋势判断：{trend['trend_description']}（合计 {s['total']}，均值 {s['mean']}，峰值 {s['max']}，谷值 {s['min']}）。"
            )
        if correlation and correlation.get("success"):
            findings.append(f"相关性结论：{correlation['interpretation']}。")

        lines = ["### 核心发现"] + [f"- {item}" for item in findings]
        lines += [
            "",
            "### 数据洞察",
            "- 建议重点关注头部贡献项与尾部波动项，结合促销活动和库存周期做进一步下钻。",
            "",
            "### 业务建议",
            "- 对表现突出的核心商品/渠道加大流量和库存保障；",
            "- 对转化偏低或售后偏高的环节定期复盘原因并优化体验。",
        ]
        return "\n".join(lines)


sql_executor = SQLExecutor()
trend_analyzer = TrendAnalyzer()
correlation_analyzer = CorrelationAnalyzer()
chart_generator = ChartGenerator()
report_generator = ReportGenerator()
