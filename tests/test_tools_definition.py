"""测试工具定义"""

import pytest
import sys
import os
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from agent_tools import TOOLS


class TestToolsDefinition:
    """工具定义测试"""

    def test_tools_is_list(self):
        """测试 TOOLS 是列表"""
        assert isinstance(TOOLS, list)

    def test_tools_not_empty(self):
        """测试 TOOLS 不为空"""
        assert len(TOOLS) > 0

    def test_tool_has_correct_structure(self):
        """测试每个工具结构正确"""
        for tool in TOOLS:
            assert "type" in tool
            assert tool["type"] == "function"
            assert "function" in tool
            func = tool["function"]
            assert "name" in func
            assert "description" in func
            assert "parameters" in func
            params = func["parameters"]
            assert "type" in params
            assert params["type"] == "object"
            assert "properties" in params
            assert isinstance(params["properties"], dict)

    def test_tool_name_not_empty(self):
        """测试工具名称不为空"""
        for tool in TOOLS:
            name = tool["function"]["name"]
            assert name is not None
            assert len(name.strip()) > 0

    def test_tool_description_not_empty(self):
        """测试工具描述不为空"""
        for tool in TOOLS:
            desc = tool["function"]["description"]
            assert desc is not None
            assert len(desc.strip()) > 0

    def test_tool_parameters_have_properties(self):
        """测试工具参数有属性定义"""
        for tool in TOOLS:
            params = tool["function"]["parameters"]
            properties = params.get("properties", {})
            if "required" in params and params["required"]:
                for required_param in params["required"]:
                    assert required_param in properties

    def test_tool_search_knowledge_base_exists(self):
        """测试 search_knowledge_base 工具存在"""
        tool_names = [t["function"]["name"] for t in TOOLS]
        assert "search_knowledge_base" in tool_names

    def test_tool_web_search_exists(self):
        """测试 web_search 工具存在"""
        tool_names = [t["function"]["name"] for t in TOOLS]
        assert "web_search" in tool_names

    def test_tool_get_current_date_exists(self):
        """测试 get_current_date 工具存在"""
        tool_names = [t["function"]["name"] for t in TOOLS]
        assert "get_current_date" in tool_names

    def test_tool_create_document_exists(self):
        """测试 create_document 工具存在"""
        tool_names = [t["function"]["name"] for t in TOOLS]
        assert "create_document" in tool_names

    def test_tool_search_document_by_title_exists(self):
        """测试 search_document_by_title 工具存在"""
        tool_names = [t["function"]["name"] for t in TOOLS]
        assert "search_document_by_title" in tool_names

    def test_tool_list_documents_exists(self):
        """测试 list_documents 工具存在"""
        tool_names = [t["function"]["name"] for t in TOOLS]
        assert "list_documents" in tool_names

    def test_tool_count(self):
        """测试工具数量"""
        assert len(TOOLS) >= 10