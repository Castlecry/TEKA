# 智汇办公 AI 智能平台 - ER 图与物理数据模型

---

## 一、概念模型（E-R 图）

### 1.1 实体与关系

```
┌──────────┐     1:N     ┌──────────────┐     1:N     ┌────────────
│  Role    │────────────>│    User      │────────────>│KnowledgeBase│
│  角色    │             │    用户       │             │  知识库     │
└──────────┘             └──────────────┘             ─────┬──────┘
                                                             │ 1:N
                                                             ▼
                                                      ┌────────────┐
                                                      │  Document  │
                                                      │   文档     │
                                                      └─────┬──────┘
                                                            │ 1:N
                                                            ▼
                                                   ┌─────────────────┐
                                                   │ ContentAuditLog │
                                                   │   审核日志      │
                                                   └─────────────────┘

┌──────────┐     1:N     ┌──────────────────┐
│  User    │────────────>│ ConversationLog  │
│  用户    │             │   对话记录        │
└──────────┘             └──────────────────┘

┌──────────┐     1:N     ┌──────────────────┐
│  User    │────────────>│    Feedback      │
│  用户    │             │    反馈          │
└──────────┘             └──────────────────┘

┌──────────┐     1:N     ┌──────────────────────
│  User    │────────────>│ ConversationFavorite │
│  用户    │             │   对话收藏            │
└──────────┘             └──────────────────────┘

┌──────────────────┐
│  SystemConfig    │
│   系统配置        │  (独立实体，无外键关联)
└──────────────────
```

### 1.2 实体属性

| 实体 | 主键 | 核心属性 | 关系 |
|------|------|----------|------|
| **Role** | id | name, description, permissions | 1:N → User |
| **User** | id | username, email, password_hash, full_name, department, status, avatar | N:1 → Role, 1:N → KnowledgeBase/Document/ConversationLog/Feedback/Favorite |
| **KnowledgeBase** | id | name, description, department, owner_id, embedding_model, is_personal, module, is_shared, is_locked, status | N:1 → User, 1:N → Document |
| **Document** | id | filename, file_path, file_type, size, chunk_count, status, audit_id, audit_status, rejection_reason | N:1 → KnowledgeBase, N:1 → User, N:1 → ContentAuditLog |
| **ContentAuditLog** | id | document_id, filename, knowledge_base_id, user_id, verdict, confidence, categories, reasons, summary, raw_result, status, reviewer_id, reviewer_comment | N:1 → Document, N:1 → KnowledgeBase, N:1 → User |
| **ConversationLog** | id | conversation_id, user_id, query, answer, sources, knowledge_base_ids, module | N:1 → User |
| **Feedback** | id | conversation_id, message_id, user_id, rating, correction | N:1 → User |
| **ConversationFavorite** | id | conversation_id, message_id, user_id, title, query, answer, module | N:1 → User |
| **SystemConfig** | id | key, value, description | 无外键 |

---

## 二、物理数据模型（PostgreSQL）

### 2.1 表结构详情

#### roles（角色表）

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | SERIAL | PRIMARY KEY | 自增主键 |
| name | VARCHAR(50) | UNIQUE NOT NULL | 角色名称（admin/user） |
| description | TEXT | | 角色描述 |
| permissions | JSONB | DEFAULT '[]' | 权限列表（JSON数组） |
| created_at | TIMESTAMP | DEFAULT NOW() | 创建时间 |
| updated_at | TIMESTAMP | DEFAULT NOW() | 更新时间 |

#### users（用户表）

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | SERIAL | PRIMARY KEY | 自增主键 |
| username | VARCHAR(50) | UNIQUE NOT NULL | 用户名 |
| email | VARCHAR(100) | UNIQUE NOT NULL | 邮箱 |
| password_hash | VARCHAR(255) | NOT NULL | bcrypt密码哈希 |
| full_name | VARCHAR(100) | | 姓名 |
| department | VARCHAR(50) | | 部门 |
| role_id | INTEGER | FK → roles(id) | 角色ID |
| status | BOOLEAN | DEFAULT TRUE | 账户状态（启用/禁用） |
| avatar | VARCHAR(500) | | 头像URL |
| created_at | TIMESTAMP | DEFAULT NOW() | 创建时间 |
| updated_at | TIMESTAMP | DEFAULT NOW() | 更新时间 |

#### knowledge_bases（知识库表）

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | SERIAL | PRIMARY KEY | 自增主键 |
| name | VARCHAR(100) | NOT NULL | 知识库名称 |
| description | TEXT | | 描述 |
| department | VARCHAR(50) | | 所属部门 |
| owner_id | INTEGER | FK → users(id) | 创建者ID |
| embedding_model | VARCHAR(100) | DEFAULT 'qwen3-embedding:0.6b' | 向量嵌入模型 |
| is_personal | BOOLEAN | DEFAULT FALSE | 是否个人知识库 |
| module | VARCHAR(50) | DEFAULT 'general' | 所属模块（policy/tech/admin/general） |
| is_shared | BOOLEAN | DEFAULT FALSE | 是否共享知识库 |
| is_locked | BOOLEAN | DEFAULT FALSE | 是否系统内置（不可删除） |
| status | BOOLEAN | DEFAULT TRUE | 状态 |
| created_at | TIMESTAMP | DEFAULT NOW() | 创建时间 |
| updated_at | TIMESTAMP | DEFAULT NOW() | 更新时间 |

#### documents（文档表）

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | SERIAL | PRIMARY KEY | 自增主键 |
| knowledge_base_id | INTEGER | FK → knowledge_bases(id) | 所属知识库 |
| filename | VARCHAR(255) | NOT NULL | 文件名 |
| file_path | VARCHAR(500) | | 文件存储路径 |
| file_type | VARCHAR(50) | | 文件类型（pdf/docx/xlsx） |
| size | INTEGER | | 文件大小（字节） |
| chunk_count | INTEGER | DEFAULT 0 | 切片数量 |
| status | document_status | DEFAULT 'pending' | 处理状态（枚举） |
| uploaded_by | INTEGER | FK → users(id) | 上传者 |
| uploaded_at | TIMESTAMP | DEFAULT NOW() | 上传时间 |
| updated_at | TIMESTAMP | DEFAULT NOW() | 更新时间 |
| audit_id | INTEGER | FK → content_audit_logs(id) | 审核记录ID |
| audit_status | VARCHAR(20) | DEFAULT 'pending' | 审核状态 |
| rejection_reason | TEXT | | 拒绝原因 |

#### content_audit_logs（内容审核日志表）

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | SERIAL | PRIMARY KEY | 自增主键 |
| document_id | INTEGER | FK → documents(id) | 关联文档 |
| filename | VARCHAR(300) | NOT NULL | 文件名 |
| knowledge_base_id | INTEGER | FK → knowledge_bases(id) | 所属知识库 |
| user_id | INTEGER | FK → users(id) NOT NULL | 上传者 |
| verdict | VARCHAR(20) | NOT NULL | 审核结果（PASS/REVIEW/BLOCK） |
| confidence | REAL | DEFAULT 0.5 | 置信度（0-1） |
| categories | JSONB | DEFAULT '[]' | 命中分类 |
| reasons | JSONB | DEFAULT '[]' | 拒绝原因列表 |
| summary | TEXT | | 审核摘要 |
| raw_result | TEXT | | 完整审核结果JSON |
| status | VARCHAR(20) | DEFAULT 'pending' | 处理状态 |
| reviewer_id | INTEGER | FK → users(id) | 人工审核人 |
| reviewer_comment | TEXT | | 审核意见 |
| created_at | TIMESTAMP | DEFAULT NOW() | 创建时间 |
| reviewed_at | TIMESTAMP | | 审核时间 |

#### conversation_logs（对话记录表）

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | SERIAL | PRIMARY KEY | 自增主键 |
| conversation_id | VARCHAR(50) | INDEX | 会话ID |
| user_id | INTEGER | FK → users(id) | 用户ID |
| query | TEXT | | 用户提问 |
| answer | TEXT | | AI回答 |
| sources | JSONB | DEFAULT '[]' | 来源文档列表 |
| knowledge_base_ids | JSONB | DEFAULT '[]' | 使用的知识库ID |
| module | VARCHAR(50) | DEFAULT 'general' | 所属模块 |
| created_at | TIMESTAMP | DEFAULT NOW() | 创建时间 |

#### system_config（系统配置表）

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | SERIAL | PRIMARY KEY | 自增主键 |
| key | VARCHAR(100) | UNIQUE NOT NULL | 配置键 |
| value | TEXT | | 配置值 |
| description | TEXT | | 描述 |
| created_at | TIMESTAMP | DEFAULT NOW() | 创建时间 |
| updated_at | TIMESTAMP | DEFAULT NOW() | 更新时间 |

#### feedback（用户反馈表）

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | SERIAL | PRIMARY KEY | 自增主键 |
| conversation_id | VARCHAR(50) | INDEX | 会话ID |
| message_id | VARCHAR(50) | | 消息ID |
| user_id | INTEGER | FK → users(id) | 用户ID |
| rating | INTEGER | | 评分（1-5） |
| correction | TEXT | | 纠正内容 |
| created_at | TIMESTAMP | DEFAULT NOW() | 创建时间 |

#### conversation_favorites（对话收藏表）

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | SERIAL | PRIMARY KEY | 自增主键 |
| conversation_id | VARCHAR(50) | INDEX NOT NULL | 会话ID |
| message_id | VARCHAR(100) | INDEX | 消息ID |
| user_id | INTEGER | FK → users(id) NOT NULL | 用户ID |
| title | VARCHAR(200) | | 收藏标题 |
| query | TEXT | | 用户问题 |
| answer | TEXT | | AI回答 |
| module | VARCHAR(50) | DEFAULT 'general' | 所属模块 |
| created_at | TIMESTAMP | DEFAULT NOW() | 创建时间 |

### 2.2 枚举类型

```sql
CREATE TYPE document_status AS ENUM (
    'pending',        -- 待处理
    'processing',     -- 处理中
    'completed',      -- 已完成
    'failed',         -- 失败
    'rejected',       -- 已拒绝
    'pending_review'  -- 待人工审核
);
```

### 2.3 索引设计

| 表 | 索引字段 | 类型 | 用途 |
|----|----------|------|------|
| users | username | B-Tree | 登录查询 |
| users | email | B-Tree | 邮箱查找 |
| users | role_id | B-Tree | 角色过滤 |
| knowledge_bases | owner_id | B-Tree | 个人知识库查询 |
| knowledge_bases | module | B-Tree | 模块过滤 |
| documents | knowledge_base_id | B-Tree | 知识库文档列表 |
| documents | uploaded_by | B-Tree | 用户上传记录 |
| conversation_logs | user_id | B-Tree | 用户对话历史 |
| conversation_logs | conversation_id | B-Tree | 会话查询 |
| conversation_logs | module | B-Tree | 模块统计 |
| content_audit_logs | user_id | B-Tree | 用户审核记录 |
| content_audit_logs | verdict | B-Tree | 审核结果过滤 |
| feedback | user_id | B-Tree | 用户反馈查询 |
| conversation_favorites | user_id | B-Tree | 用户收藏查询 |

### 2.4 ER 关系图（PlantUML）

```plantuml
@startuml
skinparam linetype ortho

entity "roles" as roles {
  * id : SERIAL <<PK>>
  --
  * name : VARCHAR(50) <<UNIQUE>>
  description : TEXT
  permissions : JSONB
  created_at : TIMESTAMP
  updated_at : TIMESTAMP
}

entity "users" as users {
  * id : SERIAL <<PK>>
  --
  * username : VARCHAR(50) <<UNIQUE>>
  * email : VARCHAR(100) <<UNIQUE>>
  * password_hash : VARCHAR(255)
  full_name : VARCHAR(100)
  department : VARCHAR(50)
  role_id : INTEGER <<FK>>
  status : BOOLEAN
  avatar : VARCHAR(500)
  created_at : TIMESTAMP
  updated_at : TIMESTAMP
}

entity "knowledge_bases" as kb {
  * id : SERIAL <<PK>>
  --
  * name : VARCHAR(100)
  description : TEXT
  department : VARCHAR(50)
  owner_id : INTEGER <<FK>>
  embedding_model : VARCHAR(100)
  is_personal : BOOLEAN
  module : VARCHAR(50)
  is_shared : BOOLEAN
  is_locked : BOOLEAN
  status : BOOLEAN
  created_at : TIMESTAMP
  updated_at : TIMESTAMP
}

entity "documents" as docs {
  * id : SERIAL <<PK>>
  --
  knowledge_base_id : INTEGER <<FK>>
  * filename : VARCHAR(255)
  file_path : VARCHAR(500)
  file_type : VARCHAR(50)
  size : INTEGER
  chunk_count : INTEGER
  status : document_status
  uploaded_by : INTEGER <<FK>>
  audit_id : INTEGER <<FK>>
  audit_status : VARCHAR(20)
  rejection_reason : TEXT
  uploaded_at : TIMESTAMP
  updated_at : TIMESTAMP
}

entity "content_audit_logs" as audit {
  * id : SERIAL <<PK>>
  --
  document_id : INTEGER <<FK>>
  * filename : VARCHAR(300)
  knowledge_base_id : INTEGER <<FK>>
  * user_id : INTEGER <<FK>>
  * verdict : VARCHAR(20)
  confidence : REAL
  categories : JSONB
  reasons : JSONB
  summary : TEXT
  raw_result : TEXT
  status : VARCHAR(20)
  reviewer_id : INTEGER <<FK>>
  reviewer_comment : TEXT
  created_at : TIMESTAMP
  reviewed_at : TIMESTAMP
}

entity "conversation_logs" as conv {
  * id : SERIAL <<PK>>
  --
  conversation_id : VARCHAR(50)
  user_id : INTEGER <<FK>>
  query : TEXT
  answer : TEXT
  sources : JSONB
  knowledge_base_ids : JSONB
  module : VARCHAR(50)
  created_at : TIMESTAMP
}

entity "feedback" as feedback {
  * id : SERIAL <<PK>>
  --
  conversation_id : VARCHAR(50)
  message_id : VARCHAR(50)
  user_id : INTEGER <<FK>>
  rating : INTEGER
  correction : TEXT
  created_at : TIMESTAMP
}

entity "conversation_favorites" as fav {
  * id : SERIAL <<PK>>
  --
  * conversation_id : VARCHAR(50)
  message_id : VARCHAR(100)
  * user_id : INTEGER <<FK>>
  title : VARCHAR(200)
  query : TEXT
  answer : TEXT
  module : VARCHAR(50)
  created_at : TIMESTAMP
}

entity "system_config" as config {
  * id : SERIAL <<PK>>
  --
  * key : VARCHAR(100) <<UNIQUE>>
  value : TEXT
  description : TEXT
  created_at : TIMESTAMP
  updated_at : TIMESTAMP
}

' === 关系线（已修复基数与重复线） ===
roles ||--o{ users : "role_id"
users ||--o{ kb : "owner_id"
users ||--o{ docs : "uploaded_by"
users ||--o{ conv : "user_id"
users ||--o{ feedback : "user_id"
users ||--o{ fav : "user_id"
' 两条 user→audit 关系：PlantUML 自动正交排列，不重叠
users ||--o{ audit : "user_id (uploader)"
users ||--o{ audit : "reviewer_id (reviewer)"
kb ||--o{ docs : "knowledge_base_id"
kb ||--o{ audit : "knowledge_base_id"
' audit_id nullable → |o--o|  ； document_id nullable → |o--o{
docs |o--o| audit : "audit_id (nullable)"
docs |o--o{ audit : "document_id (nullable)"

@enduml
```

---

## 三、数据字典

### 3.1 模块枚举值

| 模块代码 | 中文名称 | 说明 |
|----------|----------|------|
| policy | 规章制度 | 考勤、薪酬、绩效、请假等制度 |
| tech | 产品技术 | API文档、架构说明、运维手册 |
| admin | 行政服务 | 场地预约、IT设备、员工福利 |
| general | 自由问答 | 通用知识、天气、计算等 |

### 3.2 审核结果枚举值

| 结果代码 | 中文名称 | 处理方式 |
|----------|----------|----------|
| PASS | 通过 | 文档自动入库 |
| REVIEW | 待审核 | 进入人工审核队列 |
| BLOCK | 拒绝 | 文档删除，返回错误 |

### 3.3 文档状态枚举值

| 状态代码 | 中文名称 | 说明 |
|----------|----------|------|
| pending | 待处理 | 刚上传，等待处理 |
| processing | 处理中 | 正在解析/向量化 |
| completed | 已完成 | 处理成功，已入库 |
| failed | 失败 | 处理失败 |
| rejected | 已拒绝 | 审核不通过 |
| pending_review | 待人工审核 | 需要人工确认 |

### 3.4 系统配置项

| 配置键 | 说明 | 默认值 |
|--------|------|--------|
| llm_model | LLM模型名称 | deepseek-v4-flash |
| llm_api_base | LLM API地址 | https://api.deepseek.com |
| embedding_model | 向量嵌入模型 | qwen3-embedding:0.6b |
| opensearch_host | OpenSearch地址 | http://localhost:9200 |
| redis_host | Redis地址 | localhost |
| redis_port | Redis端口 | 6379 |
| jwt_secret_key | JWT签名密钥 | (生产环境需修改) |
| jwt_expire_minutes | Token有效期 | 30 |
| chunk_size | 文本切片大小 | 500 |
| chunk_overlap | 切片重叠大小 | 50 |
| top_k | RAG检索数量 | 5 |
| rerank_model | Rerank模型 | bge-reranker-v2-m3 |
| content_moderation_enabled | 内容审核开关 | true |
| web_search_enabled | 联网搜索开关 | true |
