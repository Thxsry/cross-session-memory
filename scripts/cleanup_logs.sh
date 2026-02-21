#!/bin/bash
# cleanup_logs.sh - 归档和清理旧日志
#
# 功能：
#   1. 归档 30 天前的日志到 memory/archive/
#   2. 压缩 90 天前的日志
#   3. 删除 1 年前的压缩包
#
# 运行频率：每周
#
# 用法：
#   ./cleanup_logs.sh [--dry-run]
#
# 选项：
#   --dry-run    只显示将要执行的操作，不实际删除文件

set -e

WORKSPACE="${HOME}/.openclaw/workspace"
MEMORY_DIR="${WORKSPACE}/memory"
ARCHIVE_DIR="${MEMORY_DIR}/archive"
DRY_RUN=false

if [[ "$1" == "--dry-run" ]]; then
    DRY_RUN=true
    echo "[DRY-RUN] Mode enabled"
fi

# 创建归档目录
mkdir -p "$ARCHIVE_DIR"

# 时间阈值（天数）
ARCHIVE_DAYS=30
COMPRESS_DAYS=90
DELETE_DAYS=365

echo "Cleaning up memory logs..."
echo "Archive threshold: ${ARCHIVE_DAYS}d"
echo "Compress threshold: ${COMPRESS_DAYS}d"
echo "Delete threshold: ${DELETE_DAYS}d"
echo ""

# 函数：获取文件天数
get_file_age_days() {
    local file="$1"
    local file_date=$(basename "$file" .md | cut -d'-' -f1-3)
    local file_epoch=$(date -d "$file_date" +%s 2>/dev/null || echo "0")
    local now_epoch=$(date +%s)

    if [[ "$file_epoch" -eq 0 ]]; then
        echo 9999  # 无法解析日期，视为很旧
    else
        echo $(( (now_epoch - file_epoch) / 86400 ))
    fi
}

# 统计
archived_count=0
compressed_count=0
deleted_count=0

# 处理日志文件
for file in "$MEMORY_DIR"/*.md; do
    [[ -f "$file" ]] || continue

    filename=$(basename "$file")

    # 跳过非日期格式的文件
    if [[ ! "$filename" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}.*\.md$ ]]; then
        continue
    fi

    age_days=$(get_file_age_days "$file")

    # 删除
    if [[ $age_days -ge $DELETE_DAYS ]]; then
        archive_file="$ARCHIVE_DIR/${filename}.gz"
        if [[ -f "$archive_file" ]]; then
            if [[ "$DRY_RUN" == true ]]; then
                echo "[DELETE] Would delete: $archive_file (age: ${age_days}d)"
            else
                rm "$archive_file"
                echo "✓ Deleted: $archive_file"
            fi
            ((deleted_count++))
        fi

    # 压缩
    elif [[ $age_days -ge $COMPRESS_DAYS ]]; then
        archive_file="$ARCHIVE_DIR/${filename}.gz"
        if [[ ! -f "$archive_file" ]]; then
            if [[ "$DRY_RUN" == true ]]; then
                echo "[COMPRESS] Would compress: $file (age: ${age_days}d)"
            else
                gzip -c "$file" > "$archive_file"
                rm "$file"
                echo "✓ Compressed: $file → $archive_file"
            fi
            ((compressed_count++))
        fi

    # 归档
    elif [[ $age_days -ge $ARCHIVE_DAYS ]]; then
        archive_file="$ARCHIVE_DIR/$filename"
        if [[ ! -f "$archive_file" ]]; then
            if [[ "$DRY_RUN" == true ]]; then
                echo "[ARCHIVE] Would archive: $file (age: ${age_days}d)"
            else
                mv "$file" "$archive_file"
                echo "✓ Archived: $file → $archive_file"
            fi
            ((archived_count++))
        fi
    fi
done

# 清理压缩包中的删除文件
for archive_file in "$ARCHIVE_DIR"/*.md.gz; do
    [[ -f "$archive_file" ]] || continue

    filename=$(basename "$archive_file" .md.gz).md
    file_date=$(echo "$filename" | cut -d'-' -f1-3)
    file_epoch=$(date -d "$file_date" +%s 2>/dev/null || echo "0")
    now_epoch=$(date +%s)

    if [[ "$file_epoch" -eq 0 ]]; then
        continue
    fi

    age_days=$(( (now_epoch - file_epoch) / 86400 ))

    if [[ $age_days -ge $DELETE_DAYS ]]; then
        if [[ "$DRY_RUN" == true ]]; then
            echo "[DELETE] Would delete: $archive_file (age: ${age_days}d)"
        else
            rm "$archive_file"
            echo "✓ Deleted: $archive_file"
        fi
        ((deleted_count++))
    fi
done

echo ""
echo "Summary:"
echo "  Archived: $archived_count files"
echo "  Compressed: $compressed_count files"
echo "  Deleted: $deleted_count files"

if [[ "$DRY_RUN" == true ]]; then
    echo ""
    echo "Run without --dry-run to apply changes."
fi

echo "Done."
