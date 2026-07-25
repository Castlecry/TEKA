"""测试文本切片模块"""

import pytest
import sys
import os
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from text_splitter import split_text


class TestTextSplitter:
    """文本切片测试"""

    def test_split_empty_text(self):
        """测试空文本切片"""
        result = split_text("")
        assert len(result) == 0

    def test_split_short_text(self):
        """测试短文本不切片"""
        text = "这是一段很短的文本，不需要切片。"
        result = split_text(text, chunk_size=200)
        assert len(result) == 1
        assert result[0] == text

    def test_split_exact_size(self):
        """测试刚好达到 chunk_size 的文本"""
        text = "a" * 500
        result = split_text(text, chunk_size=500)
        assert len(result) == 1

    def test_split_long_text(self):
        """测试长文本切片"""
        text = "a" * 1200
        result = split_text(text, chunk_size=500, chunk_overlap=100)
        assert len(result) >= 2

    def test_split_with_overlap(self):
        """测试滑动窗口重叠"""
        text = "1234567890" * 100
        result = split_text(text, chunk_size=200, chunk_overlap=50)
        assert len(result) >= 4
        assert len(result[0]) == 200

    def test_split_paragraphs(self):
        """测试多段落文本切片"""
        text = """第一段内容。

第二段内容。

第三段内容。"""
        result = split_text(text, chunk_size=100)
        assert len(result) >= 1

    def test_split_chinese_text(self):
        """测试中文文本切片"""
        text = "你好" * 500
        result = split_text(text, chunk_size=500)
        assert len(result) >= 2

    def test_split_no_overlap(self):
        """测试无重叠切片"""
        text = "abc" * 200
        result = split_text(text, chunk_size=200, chunk_overlap=0)
        assert len(result) >= 2

    def test_split_large_overlap(self):
        """测试大重叠切片"""
        text = "xyz" * 100
        result = split_text(text, chunk_size=150, chunk_overlap=100)
        assert len(result) >= 1

    def test_split_one_sentence(self):
        """测试单句超长文本"""
        text = "测试" * 600
        result = split_text(text, chunk_size=200)
        assert len(result) >= 3