#!/usr/bin/env bash
# ============================================
# Noctalia 配置同步脚本：检查软链 -> 校验配置 -> 提交 -> 拉取变基 -> 推送
#
# 只提交 ArchLinuxConfigs/noctalia/，仓库里其它改动（niri/、nvim/ …）不碰。
#
# 用法:
#   ./sync.sh                 同步并推送
#   ./sync.sh -m "改了什么"    自定义提交信息
#   ./sync.sh --dry-run       只显示要提交的内容，不提交不推送
#   ./sync.sh --no-push       只本地提交
#   ./sync.sh --force         软链断了也继续（不推荐）
# ============================================
set -euo pipefail

NOCT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(git -C "$NOCT_DIR" rev-parse --show-toplevel)"

CONFIG_DIR="${NOCTALIA_CONFIG_HOME:-${XDG_CONFIG_HOME:-$HOME/.config}}/noctalia"
STATE_DIR="${NOCTALIA_STATE_HOME:-${XDG_STATE_HOME:-$HOME/.local/state}}/noctalia"
DATA_DIR="${NOCTALIA_DATA_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}}/noctalia"

REMOTE="origin"
BRANCH="main"
DRY_RUN=false
PUSH=true
FORCE=false
COMMIT_MSG=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        -m|--message) COMMIT_MSG="$2"; shift 2 ;;
        --dry-run)    DRY_RUN=true; shift ;;
        --no-push)    PUSH=false; shift ;;
        --force)      FORCE=true; shift ;;
        -b|--branch)  BRANCH="$2"; shift 2 ;;
        -h|--help)    sed -n '3,14p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "未知参数: $1" >&2; exit 1 ;;
    esac
done

say()  { printf '%s\n' "$*"; }
warn() { printf '\033[33m%s\033[0m\n' "$*"; }
err()  { printf '\033[31m%s\033[0m\n' "$*"; }

BROKEN=0

check_link() { # $1 仓库源, $2 本机目标, $3 说明
    [[ -e "$1" ]] || return 0
    if [[ -L "$2" && "$(readlink -f -- "$2")" == "$(readlink -f -- "$1")" ]]; then
        say "  ✓ $3"
    else
        warn "  ✗ $3 没有指向仓库：$2"
        BROKEN=1
    fi
}

say "🚀 Noctalia 同步 ($(date '+%Y-%m-%d %H:%M:%S'))"
say "仓库: $REPO_DIR"
say ""

say "① 检查软链"
check_link "$NOCT_DIR/config.toml"   "$CONFIG_DIR/config.toml"   "config.toml"
check_link "$NOCT_DIR/palettes"      "$CONFIG_DIR/palettes"      "palettes/"
check_link "$NOCT_DIR/settings.toml" "$STATE_DIR/settings.toml"  "settings.toml"
check_link "$NOCT_DIR/colorschemes"  "$CONFIG_DIR/colorschemes"  "colorschemes/"
check_link "$NOCT_DIR/hooks"         "$CONFIG_DIR/hooks"         "hooks/"
check_link "$NOCT_DIR/local-plugins" "$DATA_DIR/plugins"         "local-plugins/"

if [[ "$BROKEN" -eq 1 ]]; then
    warn ""
    warn "有软链没接上，仓库里的文件是旧的。先运行 $NOCT_DIR/link.sh 修复。"
    if ! $FORCE; then
        err "已中止（确实要继续就加 --force）。"
        exit 1
    fi
fi

say ""
say "② 校验配置"
if command -v noctalia >/dev/null 2>&1; then
    if VALIDATE_OUT="$(noctalia config validate 2>&1)"; then
        say "  $(printf '%s\n' "$VALIDATE_OUT" | tail -n 1)"
        printf '%s\n' "$VALIDATE_OUT" | grep -q '^WARN' && \
            warn "  （有警告，见 noctalia config validate 的完整输出）"
    else
        err "  配置校验失败："
        printf '%s\n' "$VALIDATE_OUT" | sed 's/^/    /'
        if ! $FORCE; then
            err "已中止（修复后再同步，或加 --force 强行提交）。"
            exit 1
        fi
    fi
else
    warn "  未找到 noctalia 命令，跳过校验"
fi

say ""
say "③ 提交 noctalia/ 的改动"
cd "$REPO_DIR"

if [[ -z "$(git status --porcelain -- "$NOCT_DIR")" ]]; then
    say "  没有改动。"
else
    if $DRY_RUN; then
        git add -A --dry-run -- "$NOCT_DIR" | sed 's/^/  /'
    else
        git add -A -- "$NOCT_DIR"
        if [[ -z "$COMMIT_MSG" ]]; then
            COMMIT_MSG="noctalia: sync $(date '+%Y-%m-%d %H:%M')"
        fi
        git commit -m "$COMMIT_MSG"
        say "  ✅ 已提交: $COMMIT_MSG"
    fi
fi

if $DRY_RUN; then
    say ""
    say "（--dry-run：到此为止，没有提交，也没有推送）"
    exit 0
fi

say ""
say "④ 拉取远程更新"
if ! git fetch "$REMOTE" "$BRANCH"; then
    err "无法连接远程仓库（网络或 ssh key），本地提交已保留。"
    exit 1
fi
if [[ "$(git rev-parse HEAD)" != "$(git rev-parse "$REMOTE/$BRANCH")" ]]; then
    say "  远程有新提交，变基（自动暂存工作区其它改动）"
    if ! git pull --rebase --autostash "$REMOTE" "$BRANCH"; then
        err "变基冲突，先手动解决："
        git diff --name-only --diff-filter=U | sed 's/^/    /'
        err "然后 git rebase --continue（或 git rebase --abort）"
        exit 1
    fi
else
    say "  本地已是最新。"
fi

say ""
if $PUSH; then
    say "⑤ 推送"
    if git status -sb | grep -q '\[ahead'; then
        git push "$REMOTE" "$BRANCH"
        say "  ✅ 推送完成。"
    else
        say "  没有需要推送的内容。"
    fi
else
    say "⑤ 按 --no-push 跳过推送（本地提交已保留）"
fi

say ""
say "🎉 完成 ($(date '+%Y-%m-%d %H:%M:%S'))"
