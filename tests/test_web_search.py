"""测试联网搜索模块"""

import pytest
import sys
import os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from web_search import web_search


class TestWebSearch:
    """联网搜索测试"""

    def test_web_search_returns_list(self):
        """测试搜索返回列表"""
        results = web_search("test query")
        assert isinstance(results, list)

    def test_web_search_empty_query(self):
        """测试空查询搜索"""
        results = web_search("")
        assert isinstance(results, list)

    def test_web_search_result_structure(self):
        """测试搜索结果结构"""
        results = web_search("人工智能 2026")
        if len(results) > 0:
            result = results[0]
            assert "title" in result
            assert "url" in result
            assert "content" in result

    def test_web_search_result_types(self):
        """测试搜索结果字段类型"""
        results = web_search("test")
        for result in results:
            assert isinstance(result["title"], str)
            assert isinstance(result["url"], str)
            assert isinstance(result["content"], str)

    def test_web_search_url_valid(self):
        """测试搜索结果 URL 有效"""
        results = web_search("python programming")
        for result in results:
            url = result.get("url", "")
            assert url.startswith("http://") or url.startswith("https://")

    def test_web_search_title_not_empty(self):
        """测试搜索结果标题不为空"""
        results = web_search("machine learning")
        for result in results:
            title = result.get("title", "")
            assert len(title.strip()) > 0

    def test_web_search_content_not_empty(self):
        """测试搜索结果内容不为空"""
        results = web_search("data science")
        for result in results:
            content = result.get("content", "")
            assert len(content.strip()) > 0