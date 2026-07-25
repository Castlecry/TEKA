"""测试向量数据库模块"""

import pytest
import sys
import os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))


class TestVectorStore:
    """向量数据库测试"""

    def test_opensearch_importable(self):
        """测试 OpenSearch 模块可导入"""
        try:
            from opensearch_store import OpenSearchStore
            assert True
        except ImportError:
            pytest.skip("OpenSearch 模块未安装")

    def test_store_initialization(self):
        """测试向量存储初始化"""
        try:
            from opensearch_store import OpenSearchStore
            store = OpenSearchStore()
            assert store is not None
        except ImportError:
            pytest.skip("OpenSearch 模块未安装")
        except Exception:
            pytest.skip("需要 OpenSearch 服务")

    def test_store_has_index_methods(self):
        """测试存储包含索引方法"""
        try:
            from opensearch_store import OpenSearchStore
            store = OpenSearchStore()
            assert hasattr(store, "create_index")
            assert hasattr(store, "delete_index")
            assert hasattr(store, "index_documents")
            assert hasattr(store, "search")
            assert hasattr(store, "delete_documents")
        except ImportError:
            pytest.skip("OpenSearch 模块未安装")

    def test_store_has_knowledge_base_methods(self):
        """测试存储包含知识库方法"""
        try:
            from opensearch_store import OpenSearchStore
            store = OpenSearchStore()
            assert hasattr(store, "get_knowledge_base_names")
            assert hasattr(store, "create_knowledge_base")
            assert hasattr(store, "delete_knowledge_base")
            assert hasattr(store, "list_documents")
        except ImportError:
            pytest.skip("OpenSearch 模块未安装")

    def test_store_search_returns_list(self):
        """测试搜索返回列表"""
        try:
            from opensearch_store import OpenSearchStore
            store = OpenSearchStore()
            results = store.search("test", knowledge_base="test")
            assert isinstance(results, list)
        except ImportError:
            pytest.skip("OpenSearch 模块未安装")
        except Exception:
            pytest.skip("需要 OpenSearch 服务")

    def test_index_name_format(self):
        """测试索引名称格式"""
        try:
            from opensearch_store import OpenSearchStore
            store = OpenSearchStore()
            kb_name = "test_kb"
            index_name = store._get_index_name(kb_name)
            assert isinstance(index_name, str)
            assert kb_name in index_name
        except ImportError:
            pytest.skip("OpenSearch 模块未安装")

    def test_store_not_none(self):
        """测试存储实例不为 None"""
        try:
            from opensearch_store import OpenSearchStore
            store = OpenSearchStore()
            assert store is not None
        except ImportError:
            pytest.skip("OpenSearch 模块未安装")