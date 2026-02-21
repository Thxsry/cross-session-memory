#!/bin/bash
# maintain_events.sh - 维护 RECENT_EVENTS.md 的 24h 滚动窗口
#
# 功能：
#   1. 从 memory/*.md 提取最近 24h 的关键事件
#   2. 写入 RECENT_EVENTS.md
#   3. 清理过期条目
#
# 运行频率：每小时（crontab: 0 * * * *）
#
# 用法：
#   ./maintain_events.sh [--dry-run]
#
# 选项：
#   --dry-run    只显示将要执行的操作，不实际修改文件

set -e

# 配置
WORKSPACE="${HOME}/.openclaw/workspace"
MEMORY_DIR="${WORKSPACE}/memory"
RECENT_EVENTS="${WORKSPACE}/RECENT_EVENTS.md"
EVENT_TTL_HOURS=${EVENT_TTL_HOURS:-24}
DRY_RUN=false

# 解析参数
if [[ "$1" == "--dry-run" ]]; then
    DRY_RUN=true
    echo "[DRY-RUN] Mode enabled"
fi

# 检查文件和目录
if [[ ! -d "$MEMORY_DIR" ]]; then
    echo "Error: memory directory not found: $MEMORY_DIR"
    exit 1
fi

# 计算时间阈值
THRESHOLD=$(date -d "${EVENT_TTL_HOURS} hours ago" +%s 2>/dev/null || date -v-${EVENT_TTL_HOURS}H +%s)

echo "Maintaining RECENT_EVENTS.md..."
echo "Event TTL: ${EVENT_TTL_HOURS}h"
echo "Threshold: $(date -d "@$THRESHOLD" "+%Y-%m-%d %H:%M" 2>/dev/null || date -r "$THRESHOLD" "+%Y-%m-%d %H:%M")"

# 临时文件
TEMP_FILE=$(mktemp)
trap "rm -f $TEMP_FILE" EXIT

# 写入头部
cat > "$TEMP_FILE" << 'EOF'
# Recent Events (24h Rolling)

> Auto-loaded on session startup. Events older than 24h archived to daily logs.
> Maintained by scripts/maintain_events.sh

EOF

# 函数：提取事件并检查时间
extract_events() {
    local file="$1"
    local file_date=$(basename "$file" .md)
    local file_timestamp=$(date -d "$file_date" +%s 2>/dev/null || echo "0")

    # 跳过阈值之前的文件
    if [[ "$file_timestamp" -lt "$THRESHOLD" ]]; then
        return
    fi

    # 提取以 "###" 开头的事件块
    local in_event=false
    local event_time=""
    local event_content=""

    while IFS= read -r line; do
        if [[ "$line" =~ ^###\ ([0-9]{2}:[0-9]{2})\ -\ (.+)$ ]]; then
            # 新事件开始
            if [[ -n "$event_content" ]]; then
                # 输出上一个事件
                echo "$event_content"
                event_content=""
            fi

            event_time="${BASH_REMATCH[1]}"
            event_content="### ${file_date} ${event_time} - ${BASH_REMATCH[2]}"

            # 检查事件时间是否在阈值内
            local full_timestamp="${file_date}T${event_time}"
            local event_epoch=$(date -d "$full_timestamp" +%s 2>/dev/null || echo "0")

            if [[ "$event_epoch" -ge "$THRESHOLD" ]]; then
                in_event=true
            else
                in_event=false
                event_content=""
            fi
        elif [[ "$in_event" == true ]]; then
            event_content+=$'\n'"$line"
        fi
    done < "$file"

    # 输出最后一个事件
    if [[ -n "$event_content" ]]; then
        echo "$event_content"
    fi
}

# 按日期倒序处理日志文件
for file in $(ls -r "$MEMORY_DIR"/*.md 2>/dev/null | grep -E '[0-9]{4}-[0-9]{2}-[0-9]{2}\.md$'); do
    if [[ -f "$file" ]]; then
        echo "Processing: $(basename "$file")"
        extract_events "$file" >> "$TEMP_FILE"
    fi
done

# 添加分隔线
echo "" >> "$TEMP_FILE"
echo "---" >> "$TEMP_FILE"
echo "<!-- Last updated: $(date "+%Y-%m-%d %H:%M:%S") -->" >> "$TEMP_FILE"

# 显示或应用更改
if [[ "$DRY_RUN" == true ]]; then
    echo ""
    echo "=== Preview of RECENT_EVENTS.md ==="
    head -30 "$TEMP_FILE"
    echo "..."
else
    # 备份现有文件
    if [[ -f "$RECENT_EVENTS" ]]; then
        cp "$RECENT_EVENTS" "${RECENT_EVENTS}.bak"
    fi

    # 写入新文件
    mv "$TEMP_FILE" "$RECENT_EVENTS"
    echo "✓ RECENT_EVENTS.md updated"
fi

echo "Done."
