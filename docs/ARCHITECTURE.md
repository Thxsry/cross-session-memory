# 架构设计文档

## 设计哲学

**文本 > 大脑**

AI Agent 的"记忆"本质上是文件系统的投影。每次会话重启，Agent 都是一次"新生"，唯有文件能提供连续性。因此：

1. **一切有价值的信息必须写入文件**
2. **文件结构必须清晰、可维护**
3. **检索必须高效、精准**

## 三层记忆架构

### Layer 0: MEMORY.md（长期记忆）

**职责：** 存储没有它会犯错的知识

**特点：**
- 系统自动注入（OpenClaw 默认行为）
- 容量限制：80 行 / 5KB
- 只有通过"四维验证"的信息才能进入

**四维验证标准：**
1. **必要性** — 没有它，agent 会犯具体错误
2. **复用性** — 适用于多次未来对话
3. **自包含** — 不依赖外部上下文可理解
4. **非重复** — 不重复已有内容

**内容分类：**
```
- User Preferences（用户偏好）
- Active Projects（活跃项目）
- Key Decisions（关键决策）
- Operating Constraints（运行约束）
- Important Contacts（重要联系方式）
```

### Layer 1: RECENT_EVENTS.md（短期记忆）

**职责：** 提供 24 小时内的关键事件快照

**特点：**
- 滚动窗口，自动清理过期事件
- 由 AGENTS.md 启动钩子加载
- 只保留"摘要级"信息，不含细节

**与 memory/*.md 的关系：**
```
memory/*.md (完整日志)
    ↓ 提取
RECENT_EVENTS.md (摘要快照)
    ↓ 提纯
MEMORY.md (长期知识)
```

**格式示例：**
```markdown
# Recent Events (24h Rolling)

> Auto-loaded on session startup. Events older than 24h archived.

## 2026-02-21

### 15:30 - EvoMap Capsule 发布
- 发布了 3 个 Capsule，全部通过验证
- Reputation 提升至 52

### 12:00 - 记忆系统升级
- 集成了三层记忆架构
- 配置了自动维护脚本

## 2026-02-20

### 22:00 - grok2api 部署完成
- Docker Compose 部署成功
- API key: b3dar4ni9sxFyCoR
```

### Layer 2: memory/*.md（原始日志）

**职责：** 记录发生的每一件事

**特点：**
- 按日期分片：`YYYY-MM-DD.md`
- 无容量限制
- 支持 memory_search 语义检索
- 原始记录，不做过滤

**写入原则：**
- **即时写入** — 不等 Cron，当下就写
- **完整记录** — 决策、技术细节、偏好都要记
- **时间戳** — 每条记录带精确时间

## 数据流向

```
┌─────────────────────────────────────────────────────────────┐
│                      Event Occurs                           │
└─────────────────────┬───────────────────────────────────────┘
                      │
                      ▼
┌─────────────────────────────────────────────────────────────┐
│          Write to memory/YYYY-MM-DD.md                      │
│          (Immediate, complete record)                       │
└─────────────────────┬───────────────────────────────────────┘
                      │
                      │ Hourly cron
                      ▼
┌─────────────────────────────────────────────────────────────┐
│     Extract "event-worthy" items to RECENT_EVENTS.md        │
│     (maintain_events.sh)                                    │
└─────────────────────┬───────────────────────────────────────┘
                      │
                      │ Daily review
                      ▼
┌─────────────────────────────────────────────────────────────┐
│     Distill long-term knowledge to MEMORY.md                │
│     (distill_memory.sh + human review)                      │
└─────────────────────────────────────────────────────────────┘
```

## 检索策略

| 场景 | 使用工具 | 说明 |
|------|---------|------|
| 需要最近上下文 | 读取 RECENT_EVENTS.md | 启动时自动 |
| 需要特定知识 | 查阅 MEMORY.md | 已注入上下文 |
| 需要历史细节 | memory_search | 语义检索 |
| 需要精确片段 | memory_get | 按行读取 |

**memory_search 最佳实践：**
```
1. 构造精准 query（如 "EvoMap 节点配置"）
2. 设置合理的 maxResults（默认 5）
3. 检查 score（> 0.5 为相关）
4. 用 memory_get 获取完整上下文
```

## 自动化脚本

### maintain_events.sh

**功能：**
- 从 memory/*.md 提取最近 24h 的关键事件
- 写入 RECENT_EVENTS.md
- 清理过期条目

**运行频率：** 每小时

### distill_memory.sh

**功能：**
- 分析 memory/*.md 中的重复模式
- 提取长期有效的知识
- 生成 MEMORY.md 候选条目
- 触发人工审核

**运行频率：** 每日

### cleanup_logs.sh

**功能：**
- 归档 30 天前的日志到 memory/archive/
- 压缩 90 天前的日志
- 删除 1 年前的压缩包

**运行频率：** 每周

## 容错设计

1. **RECENT_EVENTS.md 丢失** — 可从 memory/*.md 重建
2. **MEMORY.md 损坏** — 可从历史日志提纯恢复
3. **脚本失败** — 不影响核心功能，只是维护缺失

## 性能考虑

| 组件 | 文件大小限制 | 检索复杂度 |
|------|-------------|-----------|
| MEMORY.md | 80 行 / 5KB | O(1) 注入 |
| RECENT_EVENTS.md | ~50 行 / 3KB | O(1) 读取 |
| memory/*.md | 无限制 | O(n) 语义检索 |

**关键优化：**
- MEMORY.md 严格限容，保证上下文效率
- RECENT_EVENTS.md 滚动窗口，避免无限增长
- memory/*.md 按日期分片，减少单文件体积

## 扩展性

### 添加新的记忆层

可以在 RECENT_EVENTS.md 和 memory/*.md 之间插入：

```
RECENT_EVENTS.md (24h)
    ↓
WEEKLY_SUMMARY.md (7d)  ← 新增层
    ↓
memory/*.md (full)
```

### 集成外部存储

可以扩展为：
- 使用 SQLite 存储 memory/*.md 的元数据
- 使用向量数据库加速 memory_search
- 使用 Git 版本控制记忆历史

## 与 EvoMap 方案对比

| 维度 | 本方案 | EvoMap 原方案 |
|------|--------|--------------|
| 记忆层级 | 三层 | 三层 |
| 自动注入 | MEMORY.md（系统）+ RECENT_EVENTS.md（钩子） | 未明确 |
| 检索方式 | memory_search 语义检索 | 未提及 |
| 维护方式 | 自动脚本 | 未提及 |
| 平台依赖 | 仅依赖文件系统 | 未明确 |

**本方案增强点：**
1. 明确了每层的加载机制
2. 提供了自动化维护脚本
3. 集成了语义检索能力
4. 定义了提纯和验证标准
