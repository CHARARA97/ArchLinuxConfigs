#!/usr/bin/env bash
# ============================================
# Noctalia 配置链接脚本（幂等，可以反复执行）
#
# 把 ArchLinuxConfigs/noctalia 里的内容链接到本机：
#   config.toml   -> ~/.config/noctalia/config.toml
#   palettes/     -> ~/.config/noctalia/palettes/
#   settings.toml -> ~/.local/state/noctalia/settings.toml
#   （可选，仓库里有才链）
#   colorschemes/ -> ~/.config/noctalia/colorschemes/
#   hooks/        -> ~/.config/noctalia/hooks/
#   local-plugins/-> ~/.local/share/noctalia/plugins/
#
# 用法:
#   ./link.sh                 正常链接
#   ./link.sh --no-settings   不接管 settings.toml（这台机器保留自己的 GUI 覆盖）
#   ./link.sh --clean-legacy  顺带把 v4 遗留（settings.json / plugins.json / QML 插件）挪走
#   ./link.sh --dry-run       只打印将要做什么
# ============================================
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${NOCTALIA_CONFIG_HOME:-${XDG_CONFIG_HOME:-$HOME/.config}}/noctalia"
STATE_DIR="${NOCTALIA_STATE_HOME:-${XDG_STATE_HOME:-$HOME/.local/state}}/noctalia"
DATA_DIR="${NOCTALIA_DATA_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}}/noctalia"

DRY_RUN=false
LINK_SETTINGS=true
CLEAN_LEGACY=false

usage() { sed -n '3,18p' "$0" | sed 's/^# \{0,1\}//'; }

while [[ $# -gt 0 ]]; do
    case "$1" in
        --dry-run)      DRY_RUN=true ;;
        --no-settings)  LINK_SETTINGS=false ;;
        --clean-legacy) CLEAN_LEGACY=true ;;
        -h|--help)      usage; exit 0 ;;
        *) echo "未知参数: $1（用 --help 看用法）" >&2; exit 1 ;;
    esac
    shift
done

STAMP="$(date +%Y%m%d-%H%M%S)"

say()  { printf '%s\n' "$*"; }
warn() { printf '\033[33m%s\033[0m\n' "$*"; }

backup() {
    local p="$1"
    [[ -e "$p" || -L "$p" ]] || return 0
    local b="$p.bak.$STAMP"
    if $DRY_RUN; then say "  [dry-run] 备份 $p -> $b"; return 0; fi
    mv -- "$p" "$b"
    warn "  已备份: $b"
}

link_path() { # $1 = 仓库里的源, $2 = 本机目标
    local src="$1" dest="$2"
    if [[ ! -e "$src" ]]; then
        return 0
    fi
    if [[ -L "$dest" && "$(readlink -f -- "$dest")" == "$(readlink -f -- "$src")" ]]; then
        say "  ✓ 已链接: $dest"
        return 0
    fi
    # 目标是有内容的真实目录（比如 hooks/）：先把仓库里没有的文件并进去，不覆盖已有文件，
    # 再把原目录整体备份，最后建链。
    if [[ -d "$dest" && ! -L "$dest" && -n "$(ls -A -- "$dest" 2>/dev/null)" ]]; then
        if $DRY_RUN; then
            say "  [dry-run] 合并 $dest 的内容到 $src（不覆盖）后建链"
            return 0
        fi
        cp -an -- "$dest/." "$src/" 2>/dev/null || true
        warn "  已把 $dest 里仓库没有的文件并入 $src（不覆盖已有文件）"
    fi
    if [[ -e "$dest" || -L "$dest" ]]; then
        backup "$dest"
    fi
    if $DRY_RUN; then
        say "  [dry-run] ln -s $src $dest"
        return 0
    fi
    mkdir -p -- "$(dirname -- "$dest")"
    ln -s -- "$src" "$dest"
    say "  + 链接: $dest -> $src"
}

say "仓库:         $REPO_DIR"
say "配置目录:     $CONFIG_DIR"
say "状态目录:     $STATE_DIR"
say ""

# 旧文件名会和 config.toml 一起被加载，而且按字母序排在后面、优先级更高，
# 所以必须先挪走，否则你改 config.toml 会“不生效”。
LEGACY_TOML="$CONFIG_DIR/noctalia-config.toml"
if [[ -e "$LEGACY_TOML" && ! -L "$LEGACY_TOML" ]]; then
    warn "检测到 $LEGACY_TOML（会和 config.toml 重复加载），先备份"
    backup "$LEGACY_TOML"
fi

# ---- 必选 ----
if [[ ! -e "$REPO_DIR/config.toml" ]]; then
    warn "仓库里缺少 config.toml，跳过"
else
    link_path "$REPO_DIR/config.toml" "$CONFIG_DIR/config.toml"
fi
link_path "$REPO_DIR/palettes" "$CONFIG_DIR/palettes"

if $LINK_SETTINGS; then
    if [[ -e "$REPO_DIR/settings.toml" ]]; then
        link_path "$REPO_DIR/settings.toml" "$STATE_DIR/settings.toml"
    else
        warn "仓库里缺少 settings.toml，跳过"
    fi
else
    say "  - 按 --no-settings 跳过 settings.toml"
fi

# ---- 可选：仓库里有才链 ----
link_path "$REPO_DIR/colorschemes"  "$CONFIG_DIR/colorschemes"
link_path "$REPO_DIR/hooks"         "$CONFIG_DIR/hooks"
link_path "$REPO_DIR/local-plugins" "$DATA_DIR/plugins"

if $CLEAN_LEGACY; then
    say ""
    say "清理 v4 遗留（Noctalia v5 不再读取这些）："
    for p in "$CONFIG_DIR/settings.json" "$CONFIG_DIR/plugins.json" "$CONFIG_DIR/plugins"; do
        if [[ -e "$p" ]]; then
            backup "$p"
        else
            say "  - 不存在: $p"
        fi
    done
fi

say ""
say "完成。校验并重载："
say "  noctalia config validate"
say "  noctalia msg config-reload"
