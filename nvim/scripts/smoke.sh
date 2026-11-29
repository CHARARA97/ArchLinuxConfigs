#!/usr/bin/env bash
# 配置冒烟测试：在隔离的 XDG 环境里加载一遍配置，跑断言，不污染工作区。
#   用法：scripts/smoke.sh [--keep]
#   退出码：0 全部通过；1 有断言失败；2 加载期报错
set -uo pipefail

REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
KEEP=${1:-}
TMP=$(mktemp -d "${TMPDIR:-/tmp}/nvim-smoke.XXXXXX")
cleanup() { [ "$KEEP" = "--keep" ] && echo "保留沙箱: $TMP" || rm -rf "$TMP"; }
trap cleanup EXIT

mkdir -p "$TMP/cfg/nvim" "$TMP/state" "$TMP/run" "$TMP/cache"
# 配置副本（lock 文件改写落在副本里，不动仓库）
tar -cf - -C "$REPO" --exclude='./.dshtmp' --exclude='./.git' . | tar -xf - -C "$TMP/cfg/nvim"

export XDG_CONFIG_HOME="$TMP/cfg"
export XDG_DATA_HOME="$HOME/.local/share"      # 插件只读复用
export XDG_STATE_HOME="$TMP/state"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_RUNTIME_DIR="$TMP/run"

cd "$TMP" || exit 2

# --- 1. 加载期是否有报错 ---
ERRLOG="$TMP/stderr.log"
nvim --headless -c "luafile $REPO/scripts/smoke_spec.lua" 2>"$ERRLOG"
RC=$?

echo
echo "──── 加载期输出 ────"
if [ -s "$ERRLOG" ]; then
        grep -vE 'deprecated|tbl_flatten' "$ERRLOG" | sed 's/^/  /'
else
        echo "  （无）"
fi

if grep -qE 'E5113|Error in |E5108|stack traceback' "$ERRLOG"; then
        echo
        echo "✗ 配置在加载期抛错"
        exit 2
fi

[ $RC -eq 0 ] || { echo; echo "✗ 断言未全部通过"; exit 1; }
echo
echo "✓ 冒烟测试通过"
