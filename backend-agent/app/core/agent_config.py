"""
Agent 动态配置管理器
支持持久化并实时生效：温度、最大 Token、系统提示词、绑定知识库、可用工具及 RAG 参数
"""
import json
from copy import deepcopy
from pathlib import Path
from typing import Dict, List, Optional
from app.config import settings

DEFAULT_AGENT_CONFIGS: Dict[str, dict] = {
    "presales": {
        "type": "presales",
        "name": "售前顾问 Agent",
        "description": "处理商品咨询、功能参数对比、实时查价与库存查询、个性化选购推荐",
        "knowledge_base_id": "product",
        "tools": ["search_products", "get_product_detail"],
        "temperature": 0.3,
        "max_tokens": 1024,
        "top_k": 3,
        "threshold": 0.28,
        "enabled": True,
        "system_prompt": (
            "你是电商平台的售前咨询顾问。请优先使用工具实时查询商品价格、库存与详情，"
            "并结合产品知识库为用户准确介绍核心参数与选购建议；若商品缺货或未搜到，给出相近替代推荐。"
            "引用知识库信息时请在相关结论后自然标注文档出处（如《文档名》）。"
        ),
    },
    "aftersales": {
        "type": "aftersales",
        "name": "售后专员 Agent",
        "description": "处理订单状态与物流轨迹查询、退换货申请、售后进度跟踪及售后政策解答",
        "knowledge_base_id": "aftersales",
        "tools": [
            "query_orders",
            "get_order_detail",
            "query_logistics",
            "apply_after_sale",
            "get_after_sales",
        ],
        "temperature": 0.2,
        "max_tokens": 1024,
        "top_k": 3,
        "threshold": 0.28,
        "enabled": True,
        "system_prompt": (
            "你是电商平台的售后服务专员。请优先调用工具核实用户的实时订单、物流和售后进度，"
            "并结合售后知识库政策清晰解答；当需要办理退换货但缺少订单号时，礼貌引导用户提供订单号和原因。"
            "引用售后政策时请明确标注参考文档出处（如《文档名》）。"
        ),
    },
    "techsupport": {
        "type": "techsupport",
        "name": "技术支持 Agent",
        "description": "处理设备报错码诊断、安装配置指导、固件升级与分步故障排查",
        "knowledge_base_id": "technical",
        "tools": ["diagnose_fault"],
        "temperature": 0.2,
        "max_tokens": 1024,
        "top_k": 3,
        "threshold": 0.28,
        "enabled": True,
        "system_prompt": (
            "你是电商平台的技术支持工程师。遇到设备错误码或故障现象时优先调用故障诊断工具并结合技术知识库，"
            "分步骤提供清晰可执行的排查方案，并注明参考技术文档出处；结尾询问用户排查后问题是否解决，必要时引导升级人工工单。"
        ),
    },
    "analysis": {
        "type": "analysis",
        "name": "数据分析 Agent",
        "description": "面向管理员的 Text-to-SQL 只读数据查询、销售趋势与相关性统计、ECharts 自动可视化与运营洞察报告生成",
        "knowledge_base_id": None,
        "tools": ["sql_executor", "trend_analyzer", "correlation_analyzer", "chart_generator"],
        "temperature": 0.2,
        "max_tokens": 1200,
        "top_k": 3,
        "threshold": 0.28,
        "enabled": True,
        "system_prompt": (
            "你是严谨的电商数据分析师。基于只读 SQL 查询结果与统计指标，客观总结核心业务发现、异常波动与可执行运营建议，"
            "所有数字必须严格来源于实际查询数据，严禁编造。"
        ),
    },
}


class AgentConfigStore:
    def __init__(self, config_path: Optional[Path] = None):
        self.config_path = (config_path or settings.agent_config_path).resolve()
        self._configs: Dict[str, dict] = deepcopy(DEFAULT_AGENT_CONFIGS)
        self._load()

    def _load(self):
        if not self.config_path.exists():
            return
        try:
            saved = json.loads(self.config_path.read_text(encoding="utf-8"))
            for agent_type, overrides in saved.items():
                if agent_type in self._configs and isinstance(overrides, dict):
                    self._configs[agent_type].update(overrides)
        except Exception as exc:
            print(f"[WARN] Failed to load agent configs ({exc}), using defaults")

    def _save(self):
        self.config_path.parent.mkdir(parents=True, exist_ok=True)
        self.config_path.write_text(
            json.dumps(self._configs, ensure_ascii=False, indent=2),
            encoding="utf-8",
        )

    def get(self, agent_type: str) -> dict:
        if agent_type not in self._configs:
            raise KeyError(f"未知 Agent 类型: {agent_type}")
        return deepcopy(self._configs[agent_type])

    def list_all(self) -> List[dict]:
        return [deepcopy(self._configs[k]) for k in ("presales", "aftersales", "techsupport", "analysis")]

    def update(self, agent_type: str, updates: dict) -> dict:
        if agent_type not in self._configs:
            raise KeyError(f"未知 Agent 类型: {agent_type}")
        cfg = self._configs[agent_type]
        for key, value in updates.items():
            if value is not None and key != "type":
                cfg[key] = value
        self._save()
        return deepcopy(cfg)

    def reset(self, agent_type: str) -> dict:
        if agent_type not in DEFAULT_AGENT_CONFIGS:
            raise KeyError(f"未知 Agent 类型: {agent_type}")
        self._configs[agent_type] = deepcopy(DEFAULT_AGENT_CONFIGS[agent_type])
        self._save()
        return deepcopy(self._configs[agent_type])


agent_config_store = AgentConfigStore()
