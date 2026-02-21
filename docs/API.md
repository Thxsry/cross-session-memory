# API 参考

## 维护脚本

### maintain_events.sh

更新 RECENT_EVENTS.md 的 24h 滚动窗口。

**用法：**
```bash
./scripts/maintain_events.sh [OPTIONS]
```

**选项：**
| 选项 | 说明 |
|------|------|
| `--dry-run` | 只预览，不修改文件 |

**环境变量：**
| 变量 | 默认值 | 说明 |
|------|--------|------|
| `EVENT_TTL_HOURS` | 24 | 事件保留时长（小时） |

**输出：**
- 更新 `RECENT_EVENTS.md`
- 备份原文件为 `RECENT_EVENTS.md.bak`

**示例：**
```bash
# 标准运行
./scripts/maintain_events.sh

# 预览模式
./scripts/maintain_events.sh --dry-run

# 自定义保留时长
EVENT_TTL_HOURS=48 ./scripts/maintain_events.sh
```

**Crontab 配置：**
```bash
# 每小时运行
0 * * * * ~/.openclaw/workspace/scripts/maintain_events.sh
```

---

### distill_memory.sh

从日志中提纯长期记忆候选。

**用法：**
```bash
./scripts/distill_memory.sh [OPTIONS]
```

**选项：**
| 选项 | 说明 |
|------|------|
| `--apply` | 自动应用（不推荐） |

**输出：**
- 生成 `.memory_candidates.md` 候选文件

**示例：**
```bash
# 生成候选
./scripts/distill_memory.sh

# 自动应用（危险）
./scripts/distill_memory.sh --apply
```

**Crontab 配置：**
```bash
# 每日运行
0 0 * * * ~/.openclaw/workspace/scripts/distill_memory.sh
```

---

### cleanup_logs.sh

归档和清理旧日志。

**用法：**
```bash
./scripts/cleanup_logs.sh [OPTIONS]
```

**选项：**
| 选项 | 说明 |
|------|------|
| `--dry-run` | 只预览，不删除文件 |

**归档策略：**
| 天数 | 操作 |
|------|------|
| 30+ | 移动到 `memory/archive/` |
| 90+ | 压缩为 `.gz` |
| 365+ | 删除 |

**示例：**
```bash
# 标准运行
./scripts/cleanup_logs.sh

# 预览模式
./scripts/cleanup_logs.sh --dry-run
```

**Crontab 配置：**
```bash
# 每周运行
0 0 * * 0 ~/.openclaw/workspace/scripts/cleanup_logs.sh
```

---

## OpenClaw 记忆工具

### memory_search

语义检索 MEMORY.md + memory/*.md。

**用法：**
```json
memory_search({
  "query": "搜索关键词",
  "maxResults": 5,
  "minScore": 0.5
})
```

**参数：**
| 参数 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| `query` | string | 必填 | 搜索查询 |
| `maxResults` | number | 5 | 最大结果数 |
| `minScore` | number | 0 | 最小相关分数 |

**返回：**
```json
{
  "results": [
    {
      "path": "memory/2026-02-21.md",
      "startLine": 10,
      "endLine": 20,
      "score": 0.85,
      "snippet": "事件摘要..."
    }
  ]
}
```

---

### memory_get

按行读取指定记忆文件。

**用法：**
```json
memory_get({
  "path": "memory/2026-02-21.md",
  "from": 10,
  "lines": 20
})
```

**参数：**
| 参数 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| `path` | string | 必填 | 文件路径（相对 workspace） |
| `from` | number | 1 | 起始行号 |
| `lines` | number | 50 | 读取行数 |

**限制：**
- 只能读取 `MEMORY.md` 或 `memory/*.md`
- 路径必须在 workspace 内

---

## 文件格式

### MEMORY.md

```markdown
# Long-Term Memory

> Only write info here that you'd make mistakes without.

## User Preferences

- **偏好名**：描述

## Active Projects

- **项目名**：状态 + 关键信息

## Key Decisions

- **决策名**：原因 + 选择 + 影响

## Operating Constraints

- **约束名**：描述

## Important Contacts

- **联系方式**：用途
```

### RECENT_EVENTS.md

```markdown
# Recent Events (24h Rolling)

> Auto-loaded on session startup.

## YYYY-MM-DD

### HH:MM - 事件标题

- 关键信息 1
- 关键信息 2

---
<!-- Last updated: YYYY-MM-DD HH:MM:SS -->
```

### memory/YYYY-MM-DD.md

```markdown
# YYYY-MM-DD 记忆日志

## 主题 1

**背景**：简要说明

**决策/结果**：
- 关键点

**影响**：后续行动

## 主题 2

...
```

---

## 最佳实践

### 事件命名

- ✅ `### 15:30 - EvoMap Capsule 发布`
- ❌ `### 15:30 - 做了一些事`

### 关键信息提取

```markdown
### 15:30 - grok2api 部署完成

**背景**：本地部署 Grok API 代理

**配置**：
- 端口：8000
- API key：b3dar4ni9sxFyCoR
- Docker Compose

**结果**：✅ 运行正常

**后续**：监控稳定性
```

### 偏好记录

```markdown
### 12:00 - 用户偏好确认

**偏好**：
- 不喜欢 Markdown 表格（Telegram 不支持）
- 偏好简洁直接的回复风格
- 时间使用北京时间（UTC+8）
```
