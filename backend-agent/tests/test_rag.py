"""
RAG 引擎真实单元测试：覆盖文档解析（MD/TXT/PDF/DOCX）、ChromaDB 持久化、知识库 CRUD、上传/删除/移动、检索（similarity & MMR）与 RAG 问答
"""
import asyncio
from pathlib import Path
import zipfile
import pymupdf

from app.core.document_parser import extract_text_from_file, split_text
from app.core.rag_engine import RAGEngine


def _build_minimal_docx(target_path: Path, paragraphs: list[str]):
    body = "".join(
        f"<w:p><w:r><w:t>{text}</w:t></w:r></w:p>" for text in paragraphs
    )
    xml = (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
        f"<w:body>{body}</w:body></w:document>"
    )
    with zipfile.ZipFile(target_path, "w") as zf:
        zf.writestr("word/document.xml", xml.encode("utf-8"))


def _build_minimal_pdf(target_path: Path, text: str):
    doc = pymupdf.open()
    page = doc.new_page()
    page.insert_text((72, 72), text)
    doc.save(str(target_path))
    doc.close()


def test_document_parsers_all_formats(tmp_path: Path):
    txt_file = tmp_path / "sample.txt"
    txt_file.write_text("测试文本内容\n第二行", encoding="utf-8")
    assert "测试文本内容" in extract_text_from_file(txt_file)

    docx_file = tmp_path / "sample.docx"
    _build_minimal_docx(docx_file, ["退换货指南", "支持七天无理由退货"])
    docx_text = extract_text_from_file(docx_file)
    assert "七天无理由退货" in docx_text

    pdf_file = tmp_path / "sample.pdf"
    _build_minimal_pdf(pdf_file, "iPhone 15 Pro battery 3274mAh")
    pdf_text = extract_text_from_file(pdf_file)
    assert "3274mAh" in pdf_text

    chunks = split_text("A" * 1500, chunk_size=1000, overlap=200)
    assert len(chunks) == 2


def test_rag_engine_chromadb_persistence_and_crud(tmp_path: Path):
    kb_dir = tmp_path / "kb"
    chroma_dir = tmp_path / "chroma"

    engine = RAGEngine(base_dir=kb_dir, persist_dir=chroma_dir)
    engine.load_all_documents()
    assert len(engine.list_knowledge_bases()) == 3
    assert engine.get_stats()["vector_store"] == "chromadb"

    # 新建与编辑知识库
    created = engine.create_knowledge_base("promo", "活动知识库", "大促政策说明", "custom")
    assert created["id"] == "promo"
    updated = engine.update_knowledge_base("promo", name="促销活动库", description="双11与价保规则")
    assert updated["name"] == "促销活动库"

    # 上传文档并检索
    md_bytes = "# 价保规则\n下单后 7 天内降价支持申请价保退差价。".encode("utf-8")
    uploaded = engine.upload_document("promo", "价保说明.md", md_bytes)
    assert uploaded["chunk_count"] >= 1

    # 验证向量持久化：新建 RAGEngine 实例指向同一 ChromaDB 目录，不调用 load_all_documents 即可检索命中
    reloaded = RAGEngine(base_dir=kb_dir, persist_dir=chroma_dir)
    hits = reloaded.search("下单后降价如何申请价保", knowledge_base_id="promo", top_k=3, threshold=0.2)
    assert len(hits) >= 1
    assert hits[0]["document_name"] == "价保说明.md"

    # MMR 检索
    mmr_hits = reloaded.search("价保退差价", knowledge_base_id="promo", top_k=2, threshold=0.2, search_type="mmr")
    assert len(mmr_hits) >= 1

    # RAG 问答
    qa = asyncio.run(reloaded.ask("下单后降价怎么申请价保", knowledge_base_id="promo", threshold=0.2))
    assert "价保" in qa["answer"]
    assert len(qa["sources"]) >= 1

    # 移动文档到 product 知识库
    moved = reloaded.move_document("promo", "价保说明.md", "product")
    assert moved["to_kb_id"] == "product"
    assert len(reloaded.list_documents("promo")) == 0
    assert any(d["name"] == "价保说明.md" for d in reloaded.list_documents("product"))

    # 删除文档与知识库
    reloaded.delete_document("product", "价保说明.md")
    assert all(d["name"] != "价保说明.md" for d in reloaded.list_documents("product"))

    # BUG-05：同名不同后缀文件 chunk ID 不应互相覆盖
    reloaded.upload_document("promo", "guide.md", "Markdown 指南内容：退货时效为 7 天。".encode("utf-8"))
    reloaded.upload_document("promo", "guide.txt", "TXT 指南内容：保修期限为 12 个月。".encode("utf-8"))
    md_hits = reloaded.search("退货时效 7 天", knowledge_base_id="promo", top_k=5, threshold=0.1)
    txt_hits = reloaded.search("保修期限 12 个月", knowledge_base_id="promo", top_k=5, threshold=0.1)
    assert any(h["document_name"] == "guide.md" for h in md_hits)
    assert any(h["document_name"] == "guide.txt" for h in txt_hits)

    # BUG-04：重新上传损坏 PDF 失败时，原文件与旧向量必须完整保留
    valid_pdf_src = tmp_path / "valid_src.pdf"
    _build_minimal_pdf(valid_pdf_src, "iPhone 15 Pro battery 3274mAh")
    reloaded.upload_document("promo", "valid.pdf", valid_pdf_src.read_bytes())
    before_hits = reloaded.search("3274mAh", knowledge_base_id="promo", top_k=3, threshold=0.1)
    assert any(h["document_name"] == "valid.pdf" for h in before_hits)
    try:
        reloaded.upload_document("promo", "valid.pdf", b"not-a-valid-pdf-binary")
        assert False, "损坏 PDF 应当抛出解析异常"
    except Exception:
        pass
    after_hits = reloaded.search("3274mAh", knowledge_base_id="promo", top_k=3, threshold=0.1)
    assert any(h["document_name"] == "valid.pdf" for h in after_hits)

    reloaded.delete_knowledge_base("promo")
    assert "promo" not in reloaded.knowledge_bases
