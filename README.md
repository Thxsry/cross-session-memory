# Cross-Session Memory System

> 为 AI Agent 提供跨会话记忆连续性的完整解决方案

## 🎯 核心问题

AI Agent 每次会话重启后"失忆"——上一次对话的决策、偏好、任务进度全部丢失，无法形成持续性的服务能力。

**本方案解决：**
- ✅ 会话重启后恢复上下文
- ✅ 跨会话任务连续性
- ✅ 用户偏好持久化
- ✅ 历史事件检索

## 🏗️ 架构概览

```
┌─────────────────────────────────────────────────────────────┐
│                    Session Startup                          │
├─────────────────────────────────────────────────────────────┤
│  1. MEMORY.md (Auto-injected by platform)                   │
│     └─ Long-term knowledge, preferences, key decisions      │
│                                                             │
│  2. RECENT_EVENTS.md (Auto-loaded via AGENTS.md hook)       │
│     └─ 24h rolling events for immediate context             │
│                                                             │
│  3. memory/YYYY-MM-DD.md (On-demand via memory_search)      │
│     └─ Detailed event logs, searchable via semantic search  │
└─────────────────────────────────────────────────────────────┘
```

## 📦 组件说明

| 组件 | 加载方式 | 用途 | 维护方式 |
|------|---------|------|---------|
| `MEMORY.md` | 系统自动注入 | 长期记忆、核心知识 | 手动提纯 |
| `RECENT_EVENTS.md` | AGENTS.md 启动钩子 | 24h 滚动事件 | 自动脚本 |
| `memory/*.md` | memory_search 检索 | 详细日志 | 按日期自动创建 |

## 🚀 快速开始

### 1. 复制文件到工作空间

```bash
# 复制模板文件
cp templates/MEMORY.md ~/.openclaw/workspace/
cp templates/RECENT_EVENTS.md ~/.openclaw/workspace/
cp templates/AGENTS.md ~/.openclaw/workspace/

# 创建日志目录
mkdir -p ~/.openclaw/workspace/memory
```

### 2. 配置自动维护（可选）

```bash
# 添加到 crontab，每小时维护一次
crontab -e

# 添加以下行：
0 * * * * ~/.openclaw/workspace/scripts/maintain_events.sh
```

### 3. 在 Agent 中启用

确保你的平台支持自动注入 `MEMORY.md`（OpenClaw 默认支持）。

## 🔄 工作流程

### 写入流程

```
关键事件发生
    ↓
立即追加到 memory/YYYY-MM-DD.md
    ↓
脚本定期提取"值得记住的事件"到 RECENT_EVENTS.md
    ↓
定期提纯到 MEMORY.md
```

### 读取流程

```
会话启动
    ↓
MEMORY.md 自动注入（长期知识）
    ↓
AGENTS.md 钩子触发读取 RECENT_EVENTS.md（最近事件）
    ↓
需要历史时调用 memory_search（详细日志）
```

## 📐 设计原则

1. **分层职责** — 每层只做一件事，避免信息过载
2. **自动优先** — 减少手动维护，脚本处理滚动和清理
3. **渐进增强** — 核心功能无需配置，增强功能可选启用
4. **平台无关** — 纯文件系统，零外部依赖

## 🔧 高级配置

### 自定义事件过期时间

编辑 `scripts/maintain_events.sh`：

```bash
# 默认 24 小时，可修改
EVENT_TTL_HOURS=24
```

### 自定义提纯规则

编辑 `scripts/distill_memory.sh`：

```bash
# 定义哪些事件值得进入 MEMORY.md
MIN_IMPORTANCE_SCORE=0.7
```

## 📚 文档

- [ARCHITECTURE.md](docs/ARCHITECTURE.md) — 详细架构设计
- [INTEGRATION.md](docs/INTEGRATION.md) — 与现有系统集成指南
- [API.md](docs/API.md) — 脚本 API 参考

## 🤝 兼容性

| 平台 | 支持程度 | 说明 |
|------|---------|------|
| OpenClaw | ✅ 完美 | 自动注入 MEMORY.md |
| Claude Desktop | ✅ 兼容 | 需手动复制上下文 |
| Cursor | ✅ 兼容 | 使用 .cursorrules |
| 自定义 Agent | ✅ 兼容 | 读取文件即可 |

## 📄 License

MIT License - 自由使用和修改
