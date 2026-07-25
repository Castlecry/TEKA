-- ============================================================
-- 智汇办公 AI 智能平台 - 数据库初始化脚本
-- 数据库类型: PostgreSQL
-- 包含: 建表语句 + 示例数据
-- ============================================================

-- ============================================================
-- 第一部分: 建表语句
-- ============================================================

-- 角色表
CREATE TABLE IF NOT EXISTS roles (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(50)  NOT NULL UNIQUE,
    description TEXT,
    permissions JSONB DEFAULT '[]'::jsonb,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 用户表
CREATE TABLE IF NOT EXISTS users (
    id            SERIAL PRIMARY KEY,
    username      VARCHAR(50)  NOT NULL UNIQUE,
    email         VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name     VARCHAR(100),
    department    VARCHAR(50),
    role_id       INTEGER REFERENCES roles(id),
    status        BOOLEAN DEFAULT TRUE,
    avatar        VARCHAR(500),
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 知识库表
CREATE TABLE IF NOT EXISTS knowledge_bases (
    id              SERIAL PRIMARY KEY,
    name            VARCHAR(100) NOT NULL,
    description     TEXT,
    department      VARCHAR(50),
    owner_id        INTEGER REFERENCES users(id),
    embedding_model VARCHAR(100) DEFAULT 'qwen3-embedding:0.6b',
    is_personal     BOOLEAN DEFAULT FALSE,
    module          VARCHAR(50)  DEFAULT 'general',
    is_shared       BOOLEAN DEFAULT FALSE,
    is_locked       BOOLEAN DEFAULT FALSE,
    status          BOOLEAN DEFAULT TRUE,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 文档表
CREATE TYPE document_status AS ENUM ('pending', 'processing', 'completed', 'failed', 'rejected', 'pending_review');

CREATE TABLE IF NOT EXISTS documents (
    id                SERIAL PRIMARY KEY,
    knowledge_base_id INTEGER REFERENCES knowledge_bases(id),
    filename          VARCHAR(255) NOT NULL,
    file_path         VARCHAR(500),
    file_type         VARCHAR(50),
    size              INTEGER,
    chunk_count       INTEGER DEFAULT 0,
    status            document_status DEFAULT 'pending',
    uploaded_by       INTEGER REFERENCES users(id),
    uploaded_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    audit_id          INTEGER,
    audit_status      VARCHAR(20) DEFAULT 'pending',
    rejection_reason  TEXT
);

-- 内容审核日志表
CREATE TABLE IF NOT EXISTS content_audit_logs (
    id               SERIAL PRIMARY KEY,
    document_id      INTEGER REFERENCES documents(id),
    filename         VARCHAR(300) NOT NULL,
    knowledge_base_id INTEGER REFERENCES knowledge_bases(id),
    user_id          INTEGER NOT NULL REFERENCES users(id),
    verdict          VARCHAR(20) NOT NULL,  -- PASS / REVIEW / BLOCK
    confidence       REAL DEFAULT 0.5,
    categories       JSONB DEFAULT '[]'::jsonb,
    reasons          JSONB DEFAULT '[]'::jsonb,
    summary          TEXT,
    raw_result       TEXT,
    status           VARCHAR(20) DEFAULT 'pending',
    reviewer_id      INTEGER REFERENCES users(id),
    reviewer_comment TEXT,
    created_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    reviewed_at      TIMESTAMP
);

-- 对话记录表
CREATE TABLE IF NOT EXISTS conversation_logs (
    id                  SERIAL PRIMARY KEY,
    conversation_id     VARCHAR(50),
    user_id             INTEGER REFERENCES users(id),
    query               TEXT,
    answer              TEXT,
    sources             JSONB DEFAULT '[]'::jsonb,
    knowledge_base_ids  JSONB DEFAULT '[]'::jsonb,
    module              VARCHAR(50) DEFAULT 'general',
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 系统配置表
CREATE TABLE IF NOT EXISTS system_config (
    id          SERIAL PRIMARY KEY,
    key         VARCHAR(100) NOT NULL UNIQUE,
    value       TEXT,
    description TEXT,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 用户反馈表
CREATE TABLE IF NOT EXISTS feedback (
    id              SERIAL PRIMARY KEY,
    conversation_id VARCHAR(50),
    message_id      VARCHAR(50),
    user_id         INTEGER REFERENCES users(id),
    rating          INTEGER,
    correction      TEXT,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 对话收藏表
CREATE TABLE IF NOT EXISTS conversation_favorites (
    id              SERIAL PRIMARY KEY,
    conversation_id VARCHAR(50)  NOT NULL,
    message_id      VARCHAR(100),
    user_id         INTEGER NOT NULL REFERENCES users(id),
    title           VARCHAR(200),
    query           TEXT,
    answer          TEXT,
    module          VARCHAR(50) DEFAULT 'general',
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 索引
CREATE INDEX IF NOT EXISTS idx_users_username ON users(username);
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_role_id ON users(role_id);
CREATE INDEX IF NOT EXISTS idx_knowledge_bases_owner_id ON knowledge_bases(owner_id);
CREATE INDEX IF NOT EXISTS idx_knowledge_bases_module ON knowledge_bases(module);
CREATE INDEX IF NOT EXISTS idx_documents_kb_id ON documents(knowledge_base_id);
CREATE INDEX IF NOT EXISTS idx_documents_uploaded_by ON documents(uploaded_by);
CREATE INDEX IF NOT EXISTS idx_conversation_logs_user_id ON conversation_logs(user_id);
CREATE INDEX IF NOT EXISTS idx_conversation_logs_conv_id ON conversation_logs(conversation_id);
CREATE INDEX IF NOT EXISTS idx_conversation_logs_module ON conversation_logs(module);
CREATE INDEX IF NOT EXISTS idx_content_audit_user_id ON content_audit_logs(user_id);
CREATE INDEX IF NOT EXISTS idx_content_audit_verdict ON content_audit_logs(verdict);
CREATE INDEX IF NOT EXISTS idx_feedback_user_id ON feedback(user_id);
CREATE INDEX IF NOT EXISTS idx_favorites_user_id ON conversation_favorites(user_id);

-- ============================================================
-- 第二部分: 示例数据
-- ============================================================

-- 角色数据
INSERT INTO roles (name, description, permissions) VALUES
    ('admin', '管理员，拥有全部权限', '["user.create","user.read","user.update","user.delete","kb.create","kb.read","kb.update","kb.delete","doc.upload","doc.delete","audit.review","config.manage","feedback.read"]'::jsonb),
    ('user', '普通用户，基础使用权限', '["user.read","kb.read","doc.upload","feedback.create","feedback.read"]'::jsonb);

-- 用户数据（密码均为 bcrypt 加密，明文为 "123456"）
INSERT INTO users (username, email, password_hash, full_name, department, role_id, status) VALUES
    ('admin', 'admin@company.com', '$2b$12$LJ3m4ys3Lk0pKZxKxKxKxOqJ5qZ5qZ5qZ5qZ5qZ5qZ5qZ5qZ5qZ5', '系统管理员', '技术部', 1, TRUE),
    ('zhangsan', 'zhangsan@company.com', '$2b$12$LJ3m4ys3Lk0pKZxKxKxKxOqJ5qZ5qZ5qZ5qZ5qZ5qZ5qZ5qZ5qZ5', '张三', '人力资源部', 2, TRUE),
    ('lisi', 'lisi@company.com', '$2b$12$LJ3m4ys3Lk0pKZxKxKxKxOqJ5qZ5qZ5qZ5qZ5qZ5qZ5qZ5qZ5qZ5', '李四', '财务部', 2, TRUE),
    ('wangwu', 'wangwu@company.com', '$2b$12$LJ3m4ys3Lk0pKZxKxKxKxOqJ5qZ5qZ5qZ5qZ5qZ5qZ5qZ5qZ5qZ5', '王五', '技术部', 2, TRUE),
    ('zhaoliu', 'zhaoliu@company.com', '$2b$12$LJ3m4ys3Lk0pKZxKxKxKxOqJ5qZ5qZ5qZ5qZ5qZ5qZ5qZ5qZ5qZ5', '赵六', '行政部', 2, FALSE);

-- 知识库数据
INSERT INTO knowledge_bases (name, description, department, owner_id, is_personal, module, is_shared, is_locked) VALUES
    ('规章制度', '公司规章制度，包含考勤、薪酬、绩效、请假等制度文件', NULL, 1, FALSE, 'policy', TRUE, TRUE),
    ('产品技术', '产品技术文档，包含API文档、架构说明、运维手册等', NULL, 1, FALSE, 'tech', TRUE, TRUE),
    ('行政服务', '行政服务指南，包含场地预约、IT设备、员工福利等', NULL, 1, FALSE, 'admin', TRUE, TRUE),
    ('通用知识库', '通用知识问答库', NULL, 1, FALSE, 'general', TRUE, FALSE),
    ('张三的个人笔记', '张三个人整理的学习笔记', '人力资源部', 2, TRUE, 'general', FALSE, FALSE),
    ('李四的财务备忘', '李四个人的财务工作备忘', '财务部', 3, TRUE, 'general', FALSE, FALSE);

-- 文档数据
INSERT INTO documents (knowledge_base_id, filename, file_path, file_type, size, chunk_count, status, uploaded_by, audit_status) VALUES
    (1, '员工手册.pdf', '/uploads/employee_handbook.pdf', 'pdf', 2048576, 120, 'completed', 1, 'passed'),
    (1, '考勤管理制度.docx', '/uploads/attendance_policy.docx', 'docx', 524288, 35, 'completed', 1, 'passed'),
    (1, '薪酬福利制度.pdf', '/uploads/compensation_policy.pdf', 'pdf', 1048576, 60, 'completed', 1, 'passed'),
    (2, 'API接口文档.pdf', '/uploads/api_docs.pdf', 'pdf', 3145728, 200, 'completed', 1, 'passed'),
    (2, '系统架构说明.docx', '/uploads/architecture.docx', 'docx', 1572864, 80, 'completed', 1, 'passed'),
    (3, '场地预约指南.pdf', '/uploads/venue_guide.pdf', 'pdf', 786432, 25, 'completed', 1, 'passed'),
    (3, 'IT设备申领流程.docx', '/uploads/it_equipment.docx', 'docx', 262144, 15, 'completed', 1, 'passed'),
    (4, '公司简介.pdf', '/uploads/company_intro.pdf', 'pdf', 524288, 30, 'completed', 1, 'passed'),
    (5, 'Python学习笔记.pdf', '/uploads/python_notes.pdf', 'pdf', 1048576, 50, 'completed', 2, 'passed'),
    (1, '违规文档.docx', '/uploads/violation.docx', 'docx', 102400, 0, 'rejected', 2, 'rejected');

-- 内容审核日志数据
INSERT INTO content_audit_logs (document_id, filename, knowledge_base_id, user_id, verdict, confidence, categories, reasons, summary, status) VALUES
    (1, '员工手册.pdf', 1, 1, 'PASS', 0.85, '[]'::jsonb, '[]'::jsonb, '文档内容合规，未发现敏感信息', 'auto_processed'),
    (2, '考勤管理制度.docx', 1, 1, 'PASS', 0.90, '[]'::jsonb, '[]'::jsonb, '文档内容合规，未发现敏感信息', 'auto_processed'),
    (3, '薪酬福利制度.pdf', 1, 1, 'PASS', 0.88, '[]'::jsonb, '[]'::jsonb, '文档内容合规，未发现敏感信息', 'auto_processed'),
    (4, 'API接口文档.pdf', 2, 1, 'PASS', 0.92, '[]'::jsonb, '[]'::jsonb, '文档内容合规，未发现敏感信息', 'auto_processed'),
    (5, '系统架构说明.docx', 2, 1, 'PASS', 0.87, '[]'::jsonb, '[]'::jsonb, '文档内容合规，未发现敏感信息', 'auto_processed'),
    (6, '场地预约指南.pdf', 3, 1, 'PASS', 0.91, '[]'::jsonb, '[]'::jsonb, '文档内容合规，未发现敏感信息', 'auto_processed'),
    (7, 'IT设备申领流程.docx', 3, 1, 'PASS', 0.89, '[]'::jsonb, '[]'::jsonb, '文档内容合规，未发现敏感信息', 'auto_processed'),
    (8, '公司简介.pdf', 4, 1, 'PASS', 0.93, '[]'::jsonb, '[]'::jsonb, '文档内容合规，未发现敏感信息', 'auto_processed'),
    (9, 'Python学习笔记.pdf', 5, 2, 'PASS', 0.86, '[]'::jsonb, '[]'::jsonb, '文档内容合规，未发现敏感信息', 'auto_processed'),
    (10, '违规文档.docx', 1, 2, 'BLOCK', 0.95, '["商业机密","个人隐私"]'::jsonb, '["包含公司内部源代码","包含员工身份证号"]'::jsonb, '文档包含商业机密和个人隐私信息，已被拒绝', 'auto_processed');

-- 对话记录数据
INSERT INTO conversation_logs (conversation_id, user_id, query, answer, sources, knowledge_base_ids, module) VALUES
    ('conv-001', 2, '公司年假有多少天？', '根据公司《员工手册》规定：

- 工作满1年不满10年：5天年假
- 工作满10年不满20年：10天年假
- 工作满20年以上：15天年假

年假需在当年使用完毕，特殊情况可申请跨年度使用。', '[{"title":"员工手册.pdf","page":15,"snippet":"年假天数根据工龄计算..."}]'::jsonb, '[1]'::jsonb, 'policy'),
    ('conv-001', 2, '怎么申请年假？', '年假申请流程如下：

1. 登录OA系统，进入"请假申请"模块
2. 选择"年假"类型，填写起止日期
3. 提交后由直属领导审批
4. 审批通过后自动同步到考勤系统

注意：需提前3个工作日申请。', '[{"title":"员工手册.pdf","page":16,"snippet":"年假申请需提前3个工作日..."}]'::jsonb, '[1]'::jsonb, 'policy'),
    ('conv-002', 3, '报销流程是什么？', '报销流程如下：

1. 收集发票和消费凭证
2. 填写报销单（OA系统-财务模块）
3. 直属领导审批
4. 财务部审核
5. 每月15日和30日统一打款

报销时限：消费发生后30天内。', '[{"title":"员工手册.pdf","page":28,"snippet":"报销流程及注意事项..."}]'::jsonb, '[1]'::jsonb, 'policy'),
    ('conv-003', 4, 'API认证方式是什么？', '我们的API采用JWT Token认证方式：

1. 调用 /api/auth/login 获取Token
2. 在请求头中添加 Authorization: Bearer <token>
3. Token有效期30分钟，过期需重新登录

详细文档请参考《API接口文档》第3章。', '[{"title":"API接口文档.pdf","page":12,"snippet":"JWT认证机制说明..."}]'::jsonb, '[2]'::jsonb, 'tech'),
    ('conv-004', 2, '今天天气怎么样？', '抱歉，我无法直接获取天气信息。但我可以帮您搜索一下。

根据搜索结果，今天北京天气：晴转多云，气温18℃~28℃，空气质量良好。适合户外活动。', '[]'::jsonb, '[4]'::jsonb, 'general'),
    ('conv-005', 3, '帮我写一份会议纪要模板', '以下是一份标准的会议纪要模板：

---
# 会议纪要

**会议主题：**
**会议时间：**
**会议地点：**
**参会人员：**
**记录人：**

## 会议议程
1.
2.

## 讨论内容
...

## 决议事项
| 序号 | 事项 | 负责人 | 完成时间 |
|------|------|--------|----------|

---

需要我帮您生成Word文档吗？', '[]'::jsonb, '[4]'::jsonb, 'general');

-- 系统配置数据
INSERT INTO system_config (key, value, description) VALUES
    ('llm_model', 'deepseek-chat', '默认使用的LLM模型'),
    ('llm_api_base', 'https://api.deepseek.com/v1', 'LLM API地址'),
    ('llm_api_key', 'sk-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx', 'LLM API密钥（已脱敏）'),
    ('embedding_model', 'qwen3-embedding:0.6b', '向量嵌入模型'),
    ('opensearch_host', 'http://localhost:9200', 'OpenSearch地址'),
    ('redis_host', 'localhost', 'Redis地址'),
    ('redis_port', '6379', 'Redis端口'),
    ('jwt_secret_key', 'your-secret-key-change-in-production', 'JWT签名密钥'),
    ('jwt_algorithm', 'HS256', 'JWT签名算法'),
    ('jwt_expire_minutes', '30', 'JWT Token有效期（分钟）'),
    ('chunk_size', '500', '文本切片大小'),
    ('chunk_overlap', '50', '文本切片重叠大小'),
    ('top_k', '5', 'RAG检索返回的文档数量'),
    ('rerank_model', 'bge-reranker-v2-m3', 'Rerank精排模型'),
    ('max_iterations', '10', 'LangGraph最大迭代次数'),
    ('content_moderation_enabled', 'true', '是否启用内容审核'),
    ('web_search_enabled', 'true', '是否启用联网搜索'),
    ('tavily_api_key', 'tvly-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx', 'Tavily搜索API密钥（已脱敏）');

-- 用户反馈数据
INSERT INTO feedback (conversation_id, message_id, user_id, rating, correction) VALUES
    ('conv-001', 'msg-001', 2, 5, NULL),
    ('conv-001', 'msg-002', 2, 5, NULL),
    ('conv-002', 'msg-003', 3, 4, '报销时限应该是60天而不是30天'),
    ('conv-003', 'msg-004', 4, 5, NULL),
    ('conv-004', 'msg-005', 2, 3, '天气信息不够准确，建议接入实时天气API'),
    ('conv-005', 'msg-006', 3, 5, '会议纪要模板很实用');

-- 对话收藏数据
INSERT INTO conversation_favorites (conversation_id, message_id, user_id, title, query, answer, module) VALUES
    ('conv-001', 'msg-001', 2, '年假天数查询', '公司年假有多少天？', '根据公司《员工手册》规定：工作满1年不满10年5天，满10年不满20年10天，满20年以上15天。', 'policy'),
    ('conv-003', 'msg-004', 4, 'API认证方式', 'API认证方式是什么？', 'API采用JWT Token认证，调用/login获取Token，有效期30分钟。', 'tech'),
    ('conv-005', 'msg-006', 3, '会议纪要模板', '帮我写一份会议纪要模板', '标准会议纪要模板，包含会议主题、时间、地点、参会人员、议程、讨论内容、决议事项等。', 'general');

-- ============================================================
-- 第三部分: 常用查询示例
-- ============================================================

-- 查询所有知识库及其文档数量
-- SELECT kb.name, kb.module, COUNT(d.id) AS doc_count
-- FROM knowledge_bases kb
-- LEFT JOIN documents d ON kb.id = d.knowledge_base_id AND d.status = 'completed'
-- GROUP BY kb.id;

-- 查询用户的对话记录
-- SELECT cl.query, cl.answer, cl.module, cl.created_at
-- FROM conversation_logs cl
-- WHERE cl.user_id = 2
-- ORDER BY cl.created_at DESC;

-- 查询审核被拒绝的文档
-- SELECT d.filename, d.rejection_reason, cal.verdict, cal.confidence, cal.reasons
-- FROM documents d
-- JOIN content_audit_logs cal ON d.audit_id = cal.id
-- WHERE cal.verdict = 'BLOCK';

-- 查询各模块的对话统计
-- SELECT module, COUNT(*) AS total_queries, AVG(LENGTH(answer)) AS avg_answer_length
-- FROM conversation_logs
-- GROUP BY module;

-- 查询用户收藏的对话
-- SELECT cf.title, cf.query, cf.module, cf.created_at
-- FROM conversation_favorites cf
-- WHERE cf.user_id = 2
-- ORDER BY cf.created_at DESC;