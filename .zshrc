export GIT_TERMINAL_PROMPT=0
export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/ssh-agent.socket"
export NVM_DIR="$HOME/.nvm"
if [ -z "$XAUTHORITY" ]; then
    export XAUTHORITY="$XDG_RUNTIME_DIR/gdm/Xauthority"
fi
export QT_IM_MODULE=fcitx
export XMODIFIERS=@im=fcitx

HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE     # 空格开头的命令不写入历史
setopt SHARE_HISTORY
setopt APPEND_HISTORY
setopt EXTENDED_HISTORY

alias ls="ls --color=auto"
alias grep="grep --color=auto"
alias f="fastfetch"
alias how="tldr"
alias icat="kitty +kitten icat"
alias nv="neovide"
alias mpg97="python3 -u ~/scripts/MPG-97.py"
alias cfsync="cd ~/ArchLinuxConfigs && ./sync.sh -a"
alias s="steam -shutdown"          # 单字母别名，避免误触
alias cl='activate-conda'
alias so="source ~/.zshrc"

function y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd < "$tmp"
    [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
    rm -f -- "$tmp"
}

activate-conda() {
    local CONDA_BASE_PATH="$HOME/anaconda3"
    if [ -f "$CONDA_BASE_PATH/etc/profile.d/conda.sh" ]; then
        source "$CONDA_BASE_PATH/etc/profile.d/conda.sh"
    else
        export PATH="$CONDA_BASE_PATH/bin:$PATH"
    fi
    echo "Conda 已加载，现在可以使用 conda activate"
}

# 首次调用 node/npm 等命令时才加载 nvm，减少启动时间
if [ -s "$NVM_DIR/nvm.sh" ]; then
    lazy_nvm() {
        unset -f nvm node npm npx pnpm yarn
        source "$NVM_DIR/nvm.sh"
        [ -s "$NVM_DIR/bash_completion" ] && source "$NVM_DIR/bash_completion"
        "$@"
    }
    nvm()  { lazy_nvm nvm "$@"; }
    node() { lazy_nvm node "$@"; }
    npm()  { lazy_nvm npm "$@"; }
    npx()  { lazy_nvm npx "$@"; }
    pnpm() { lazy_nvm pnpm "$@"; }
    yarn() { lazy_nvm yarn "$@"; }
fi

zstyle ':completion:*' menu select
autoload -Uz compinit && compinit

# zoxide 必须在 compinit 之后初始化，补全才能正常工作
eval "$(zoxide init zsh --cmd cd)"

eval "$(starship init zsh)"

ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#474A55'
[[ -f /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && \
    source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

export FZF_DEFAULT_OPTS='--height=40% --layout=reverse --border=rounded --color=fg:#EEE7DB,bg:#08080A,hl:#FF0088,fg+:#FFFFFF,bg+:#1C1D22,info:#6E9CE3,prompt:#FF0088,pointer:#FF0088,spinner:#5ED4D7,header:#78787F'
eval "$(fzf --zsh)"    # Ctrl+R 历史 / Ctrl+T 文件 / Alt+C 目录

# zsh-syntax-highlighting 需要最后加载
ZSH_HIGHLIGHT_MAXLENGTH=512
[[ -f /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && \
    source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# 有效命令用主色 #FF0088，无效命令和括号错误用主题红 #E5656E
if (( ${+ZSH_HIGHLIGHT_STYLES} )); then
    () {
        local -A styles=(
            arg0 'fg=#FF0088'
            assign 'fg=#EEE7DB'
            autodirectory 'fg=#FF0088'
            back-dollar-quoted-argument 'fg=#B6B9C3'
            back-double-quoted-argument 'fg=#B6B9C3'
            back-quoted-argument 'fg=#B6B9C3'
            back-quoted-argument-delimiter 'fg=#8C919C'
            bracket-error 'fg=#E5656E'
            bracket-level-1 'fg=#8C919C'
            bracket-level-2 'fg=#8C919C'
            bracket-level-3 'fg=#8C919C'
            bracket-level-4 'fg=#8C919C'
            bracket-level-5 'fg=#8C919C'
            commandseparator 'fg=#686B76'
            command-substitution-delimiter 'fg=#8C919C'
            comment 'fg=#686B76'
            default 'fg=#EEE7DB'
            dollar-double-quoted-argument 'fg=#B6B9C3'
            dollar-quoted-argument 'fg=#B6B9C3'
            double-hyphen-option 'fg=#979BA6'
            double-quoted-argument 'fg=#B6B9C3'
            global-alias 'fg=#FF0088'
            globbing 'fg=#8C919C'
            history-expansion 'fg=#8C919C'
            named-fd 'fg=#8C919C'
            numeric-fd 'fg=#8C919C'
            path 'fg=#8C919C'
            precommand 'fg=#FF0088'
            process-substitution-delimiter 'fg=#8C919C'
            rc-quote 'fg=#B6B9C3'
            redirection 'fg=#8C919C'
            reserved-word 'fg=#EEE7DB'
            root 'fg=#FF0088'
            single-hyphen-option 'fg=#979BA6'
            single-quoted-argument 'fg=#B6B9C3'
            suffix-alias 'fg=#FF0088'
            unknown-token 'fg=#E5656E'
        )
        local k
        for k in ${(k)styles}; do
            ZSH_HIGHLIGHT_STYLES[$k]="${styles[$k]}"
        done
    }
fi
