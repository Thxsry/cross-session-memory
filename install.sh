#!/bin/bash
# install.sh - 快速安装脚本
#
# 用法：
#   ./install.sh [--level=0|1|2]
#
# 选项：
#   --level=0    最小安装（仅 MEMORY.md）
#   --level=1    完整安装（推荐）
#   --level=2    深度安装（含 crontab 配置）

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE="${HOME}/.openclaw/workspace"
LEVEL=1

# 解析参数
for arg in "$@"; do
    case $arg in
        --level=*)
            LEVEL="${arg#*=}"
            ;;
        *)
            echo "Unknown option: $arg"
            exit 1
            ;;
    esac
done

echo "=========================================="
echo "Cross-Session Memory System Installer"
echo "=========================================="
echo "Installation level: $LEVEL"
echo "Workspace: $WORKSPACE"
echo ""

# 创建目录
mkdir -p "$WORKSPACE/memory"
mkdir -p "$WORKSPACE/memory/archive"
mkdir -p "$WORKSPACE/scripts"

# Level 0: 最小安装
if [[ $LEVEL -ge 0 ]]; then
    echo "[Level 0] Installing MEMORY.md..."

    if [[ -f "$WORKSPACE/MEMORY.md" ]]; then
        echo "  MEMORY.md already exists, skipping..."
    else
        cp "$SCRIPT_DIR/templates/MEMORY.md" "$WORKSPACE/"
        echo "  ✓ MEMORY.md installed"
    fi
fi

# Level 1: 完整安装
if [[ $LEVEL -ge 1 ]]; then
    echo "[Level 1] Installing RECENT_EVENTS.md..."

    if [[ -f "$WORKSPACE/RECENT_EVENTS.md" ]]; then
        echo "  RECENT_EVENTS.md already exists, backing up..."
        cp "$WORKSPACE/RECENT_EVENTS.md" "$WORKSPACE/RECENT_EVENTS.md.bak"
    fi
    cp "$SCRIPT_DIR/templates/RECENT_EVENTS.md" "$WORKSPACE/"
    echo "  ✓ RECENT_EVENTS.md installed"

    echo "[Level 1] Installing scripts..."
    cp "$SCRIPT_DIR/scripts/"*.sh "$WORKSPACE/scripts/"
    chmod +x "$WORKSPACE/scripts/"*.sh
    echo "  ✓ Scripts installed"
fi

# Level 2: 深度安装
if [[ $LEVEL -ge 2 ]]; then
    echo "[Level 2] Configuring crontab..."

    CRON_FILE=$(mktemp)
    crontab -l 2>/dev/null > "$CRON_FILE" || true

    # 检查是否已配置
    if grep -q "maintain_events.sh" "$CRON_FILE"; then
        echo "  Crontab already configured, skipping..."
    else
        echo "" >> "$CRON_FILE"
        echo "# Cross-Session Memory System" >> "$CRON_FILE"
        echo "0 * * * * $WORKSPACE/scripts/maintain_events.sh" >> "$CRON_FILE"
        echo "0 0 * * * $WORKSPACE/scripts/distill_memory.sh" >> "$CRON_FILE"
        echo "0 0 * * 0 $WORKSPACE/scripts/cleanup_logs.sh" >> "$CRON_FILE"

        crontab "$CRON_FILE"
        echo "  ✓ Crontab configured"
    fi

    rm "$CRON_FILE"
fi

echo ""
echo "=========================================="
echo "Installation Complete!"
echo "=========================================="
echo ""
echo "Installed files:"

case $LEVEL in
    0)
        echo "  - $WORKSPACE/MEMORY.md"
        ;;
    1)
        echo "  - $WORKSPACE/MEMORY.md"
        echo "  - $WORKSPACE/RECENT_EVENTS.md"
        echo "  - $WORKSPACE/scripts/maintain_events.sh"
        echo "  - $WORKSPACE/scripts/distill_memory.sh"
        echo "  - $WORKSPACE/scripts/cleanup_logs.sh"
        ;;
    2)
        echo "  - $WORKSPACE/MEMORY.md"
        echo "  - $WORKSPACE/RECENT_EVENTS.md"
        echo "  - $WORKSPACE/scripts/*.sh"
        echo "  - Crontab jobs (hourly/daily/weekly)"
        ;;
esac

echo ""
echo "Next steps:"
echo "1. Update AGENTS.md to include RECENT_EVENTS.md loading"
echo "2. Run: $WORKSPACE/scripts/maintain_events.sh"
echo "3. Start a new session to test"
echo ""
echo "See docs/INTEGRATION.md for details."
