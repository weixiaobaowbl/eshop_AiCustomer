"""
多格式文档解析与文本分块
支持: .md / .txt / .pdf (PyMuPDF) / .docx (OOXML)
"""
from pathlib import Path
from typing import List
import xml.etree.ElementTree as ET
import zipfile
import pymupdf

SUPPORTED_EXTENSIONS = {".md", ".txt", ".pdf", ".docx"}


def is_supported_file(filename: str) -> bool:
    return Path(filename).suffix.lower() in SUPPORTED_EXTENSIONS


def extract_text_from_file(file_path: Path) -> str:
    ext = file_path.suffix.lower()
    if ext in {".md", ".txt"}:
        return _read_text_file(file_path)
    if ext == ".pdf":
        return _read_pdf_file(file_path)
    if ext == ".docx":
        return _read_docx_file(file_path)
    raise ValueError(f"不支持的文件格式: {ext}")


def _read_text_file(file_path: Path) -> str:
    try:
        return file_path.read_text(encoding="utf-8")
    except UnicodeDecodeError:
        return file_path.read_text(encoding="gbk", errors="replace")


def _read_pdf_file(file_path: Path) -> str:
    pages = []
    with pymupdf.open(str(file_path)) as doc:
        for page in doc:
            text = page.get_text("text").strip()
            if text:
                pages.append(text)
    return "\n\n".join(pages)


def _read_docx_file(file_path: Path) -> str:
    ns = {"w": "http://schemas.openxmlformats.org/wordprocessingml/2006/main"}
    with zipfile.ZipFile(str(file_path)) as zf:
        xml_bytes = zf.read("word/document.xml")
    root = ET.fromstring(xml_bytes)
    paragraphs = []
    for para in root.findall(".//w:p", ns):
        runs = [node.text for node in para.findall(".//w:t", ns) if node.text]
        line = "".join(runs).strip()
        if line:
            paragraphs.append(line)
    return "\n".join(paragraphs)


def split_text(text: str, chunk_size: int = 1000, overlap: int = 200) -> List[str]:
    cleaned = text.strip()
    if not cleaned:
        return []
    if len(cleaned) <= chunk_size:
        return [cleaned]

    chunks = []
    start = 0
    total_len = len(cleaned)
    step_min = max(1, chunk_size - overlap)

    while start < total_len:
        end = min(start + chunk_size, total_len)
        if end < total_len:
            end = _adjust_chunk_boundary(cleaned, start, end)
        chunk = cleaned[start:end].strip()
        if chunk:
            chunks.append(chunk)
        if end >= total_len:
            break
        start = max(start + step_min, end - overlap)

    return chunks


def _adjust_chunk_boundary(text: str, start: int, end: int) -> int:
    """尽量在段落或句末切分，避免截断句子"""
    search_start = max(start + (end - start) // 2, start)
    for sep in ("\n\n", "\n", "。", "！", "？", ". "):
        idx = text.rfind(sep, search_start, end)
        if idx != -1:
            return idx + len(sep)
    return end
