# 集成指南

## 与现有系统集成

本记忆系统设计为"渐进增强"模式，可以逐步集成到现有 AI Agent 工作流中。

---

## 集成级别

### Level 0：最小可用（推荐起点）

**只需一个文件：MEMORY.md**

```bash
# 复制模板
cp templates/MEMORY.md ~/.openclaw/workspace/
```

**效果：**
- ✅ 长期知识跨会话保持
- ✅ 零配置，开箱即用
- ❌ 无最近事件快照

**适用场景：** 初次尝试，验证价值

---

### Level 1：完整三层（推荐）

**需要：MEMORY.md + RECENT_EVENTS.md + memory/*.md**

```bash
# 复制所有模板
cp templates/MEMORY.md ~/.openclaw/workspace/
cp templates/RECENT_EVENTS.md ~/.openclaw/workspace/
cp templates/AGENTS.md ~/.openclaw/workspace/
mkdir -p ~/.openclaw/workspace/memory

# 配置自动维护
cp scripts/* ~/.openclaw/workspace/scripts/
chmod +x ~/.openclaw/workspace/scripts/*.sh

# 添加到 crontab
(crontab -l 2>/dev/null; echo "0 * * * * ~/.openclaw/workspace/scripts/maintain_events.sh") | crontab -
```

**效果：**
- ✅ 完整三层记忆
- ✅ 自动维护
- ✅ 语义检索支持

**适用场景：** 生产环境，长期使用

---

### Level 2：深度集成（高级）

**在 Level 1 基础上，自定义提纯规则**

```bash
# 编辑提纯规则
nano ~/.openclaw/workspace/scripts/distill_memory.sh

# 自定义事件过滤逻辑
nano ~/.openclaw/workspace/scripts/maintain_events.sh
```

**效果：**
- ✅ 完全自定义的记忆策略
- ✅ 适配特定业务需求

**适用场景：** 专业用户，特殊需求

---

## 平台集成

### OpenClaw（原生支持）

OpenClaw 自动注入以下文件：
- AGENTS.md
- SOUL.md
- USER.md
- MEMORY.md ✅
- TOOLS.md
- IDENTITY.md
- HEARTBEAT.md

**集成步骤：**

1. 确保 `MEMORY.md` 存在于 `~/.openclaw/workspace/`
2. 在 `AGENTS.md` 中添加启动钩子：

```markdown
## 每日唤醒

0. 读取 `RECENT_EVENTS.md` —— 加载最近 24h 的关键事件
1. 读取 `SOUL.md` —— 确认灵魂特质
2. 读取 `USER.md` —— 确认服务对象
...
```

### Claude Desktop

Claude Desktop 不自动注入文件，需使用 `.claude/` 目录：

```bash
# 创建 Claude 项目
mkdir -p ~/.claude/projects/memory-system
cd ~/.claude/projects/memory-system

# 链接或复制记忆文件
ln -s ~/.openclaw/workspace/MEMORY.md .
ln -s ~/.openclaw/workspace/RECENT_EVENTS.md .
```

### Cursor

使用 `.cursorrules` 文件：

```bash
# 创建 .cursorrules
cat > ~/.openclaw/workspace/.cursorrules << 'EOF'
Memory System Integration:
- Always read MEMORY.md for long-term context
- Read RECENT_EVENTS.md for recent events
- Use memory_search for historical queries
- Write important events to memory/YYYY-MM-DD.md immediately
EOF
```

### 自定义 Agent

在 Agent 启动脚本中添加：

```python
# Python 示例
def load_memory():
    memory = read_file("~/.openclaw/workspace/MEMORY.md")
    recent = read_file("~/.openclaw/workspace/RECENT_EVENTS.md")
    return {"long_term": memory, "recent": recent}

# 在 system prompt 中注入
system_prompt = f"""
You have access to a memory system:

Long-term Memory:
{memory['long_term']}

Recent Events:
{memory['recent']}
"""
```

---

## 与现有记忆系统共存

### 场景 1：已有 MEMORY.md

**建议：** 保留现有内容，逐步迁移

```bash
# 备份现有文件
cp ~/.openclaw/workspace/MEMORY.md ~/.openclaw/workspace/MEMORY.md.backup

# 合并模板内容（手动编辑）
# 将 templates/MEMORY.md 中的结构合并到现有文件
```

### 场景 2：已有 memory/*.md

**建议：** 直接使用，无需迁移

- 现有日志文件保持不变
- 新脚本会自动识别和处理

### 场景 3：使用其他记忆方案

**建议：** 并行运行，逐步切换

```
旧方案 ──→ 逐步迁移 ──→ 本方案
   │                      │
   └── 并行运行 ──────────┘
```

---

## 迁移检查清单

- [ ] 备份现有记忆文件
- [ ] 复制 MEMORY.md 模板
- [ ] 复制 RECENT_EVENTS.md 模板
- [ ] 更新 AGENTS.md 启动钩子
- [ ] 创建 memory/ 目录
- [ ] 安装维护脚本
- [ ] 配置 crontab
- [ ] 测试新会话记忆加载
- [ ] 验证 memory_search 功能
- [ ] 清理备份文件

---

## 常见问题

### Q: RECENT_EVENTS.md 会不会被遗忘读取？

A: 依赖 AGENTS.md 中的启动钩子。如果 Agent 忽略钩子，可改为在 MEMORY.md 中添加提示：

```markdown
## ⚠️ Session Hook

每次会话启动时，立即执行：
memory_search(query="最近事件", maxResults=5)
```

### Q: 记忆文件会无限增长吗？

A: 
- MEMORY.md 有 80 行硬限制
- RECENT_EVENTS.md 有 24h 滚动窗口
- memory/*.md 按日期分片，有归档脚本

### Q: 如何验证集成成功？

A: 在新会话中提问：
```
"我上次会话做了什么？"
"我的项目有哪些？"
"我有什么偏好？"
```

如果能正确回答，说明集成成功。

### Q: 可以只使用部分功能吗？

A: 可以。最小配置只需要 MEMORY.md。其他组件按需添加。

---

## 回滚方案

如果集成后出现问题：

```bash
# 恢复备份
cp ~/.openclaw/workspace/MEMORY.md.backup ~/.openclaw/workspace/MEMORY.md

# 移除新文件
rm ~/.openclaw/workspace/RECENT_EVENTS.md
rm -rf ~/.openclaw/workspace/scripts/maintain_*.sh

# 移除 crontab
crontab -l | grep -v "maintain_events" | crontab -
```
