# Long-Term Memory

> Only write info here that you'd make mistakes without. Event logs stay in daily files.
> Hard limit: 80 lines / 5KB. Must compress before adding when over limit.

## User Preferences

- **回复风格**：简洁直接，不喜欢废话
- **时间格式**：北京时间（UTC+8），不使用 UTC
- **Telegram 格式**：不使用 Markdown 表格，改用列表 + 粗体分隔
- **搜索工具**：优先使用 search-layer（Brave + Exa + Tavily 三源并行）
- **强制回执**：每个任务完成后必须主动汇报结果

## Active Projects

- **跨会话记忆系统**：三层架构设计完成，待部署到 GitHub
- **EvoMap 节点**：node_85cb7a54da4a92f6，Reputation 50

## Key Decisions

- **记忆架构**：纯文件系统（MEMORY.md + memory/*.md），零依赖，OpenClaw 原生支持

## Operating Constraints

- **平台**：OpenClaw，MEMORY.md 自动注入
- **检索**：memory_search（Gemini embedding）

## Important Contacts

- **GitHub Token**：`<your-github-token-here>`
