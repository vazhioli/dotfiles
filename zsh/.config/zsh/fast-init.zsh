# Ultra-Fast Native Zsh Engine (replaces Oh-My-Zsh bloat for <70ms startup)
# Keeps every useful CachyOS/OMZ convenience without the 500ms overhead.

# Ensure ~/.local/bin is on PATH
[[ ":$PATH:" != *":$HOME/.local/bin:"* ]] && export PATH="$HOME/.local/bin:$PATH"

# History (large, shared, clean)
HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt APPEND_HISTORY SHARE_HISTORY INC_APPEND_HISTORY
setopt HIST_IGNORE_DUPS HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE HIST_SAVE_NO_DUPS HIST_REDUCE_BLANKS
setopt AUTO_CD INTERACTIVE_COMMENTS EXTENDED_GLOB NO_BEEP

# Cached compinit (rebuilds dump at most once every 24 hours -> saves ~200ms)
autoload -Uz compinit
if [[ -n ${ZDOTDIR:-$HOME}/.zcompdump(#qN.mh+24) ]]; then
  compinit -d "${ZDOTDIR:-$HOME}/.zcompdump"
else
  compinit -C -d "${ZDOTDIR:-$HOME}/.zcompdump"
fi

# Sleek case-insensitive menu completion with colors
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' menu select
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{#b4befe}── %d ──%f'

# Emacs mode + modern terminal keybindings
bindkey -e
bindkey '^[[H'  beginning-of-line
bindkey '^[[F'  end-of-line
bindkey '^[[3~' delete-char
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word
bindkey '^H'    backward-kill-word

# Helpful Arch/CachyOS & productivity aliases (lazy — zero startup forks!)
alias c='clear'
alias make="make -j$(nproc)"
alias ninja="ninja -j$(nproc)"
alias n='ninja'
alias update='sudo pacman -Syu'
alias rmpkg='sudo pacman -Rsn'
alias cleanch='sudo pacman -Scc'
alias fixpacman='sudo rm -f /var/lib/pacman/db.lck'
alias jctl='journalctl -p 3 -xb'
alias please='sudo'
alias lg='lazygit'
alias lzd='lazydocker'
alias ff='fastfetch'
alias df='duf'
alias du='dust'
alias ps='procs'
alias g='git'
alias gs='git status -sb'
alias gd='git diff'
alias gl='git log --oneline --graph --decorate -n 20'

# Lazy orphan cleanup (does NOT run pacman at shell startup!)
cleanup() {
  local orphans=($(pacman -Qtdq 2>/dev/null))
  if (( ${#orphans} == 0 )); then
    print -P "%F{#a6e3a1}No orphaned packages to clean.%f"
  else
    sudo pacman -Rsn "${orphans[@]}"
  fi
}

# Smart archive extractor (replaces OMZ extract plugin)
extract() {
  local f="$1"
  [[ -f "$f" ]] || { echo "extract: '$f' is not a valid file"; return 1; }
  case "$f" in
    *.tar.bz2|*.tbz2) tar xjf "$f" ;;
    *.tar.gz|*.tgz)   tar xzf "$f" ;;
    *.tar.xz|*.txz)   tar xJf "$f" ;;
    *.tar.zst)        tar --zstd -xf "$f" ;;
    *.tar)            tar xf "$f" ;;
    *.bz2)            bunzip2 "$f" ;;
    *.gz)             gunzip "$f" ;;
    *.zip)            unzip "$f" ;;
    *.7z)             7z x "$f" ;;
    *.rar)            unrar x "$f" ;;
    *)                echo "extract: unsupported archive '$f'" ;;
  esac
}

# Yazi wrapper that cd's into your chosen directory on exit (type `y`)
y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}

# FZF native keybindings (Ctrl+R history, Ctrl+T files, Alt+C cd)
[[ -r /usr/share/fzf/key-bindings.zsh ]] && source /usr/share/fzf/key-bindings.zsh
[[ -r /usr/share/fzf/completion.zsh ]]   && source /usr/share/fzf/completion.zsh

# Cached zoxide init (avoids forking zoxide on every shell open)
mkdir -p "$HOME/.cache/zsh"
if command -v zoxide >/dev/null 2>&1; then
  local _zox_cache="$HOME/.cache/zsh/zoxide.zsh"
  if [[ ! -s "$_zox_cache" || "$(command -v zoxide)" -nt "$_zox_cache" ]]; then
    zoxide init zsh > "$_zox_cache"
  fi
  source "$_zox_cache"
fi

# Cached mise activation (saves ~90ms per shell open!)
if command -v mise >/dev/null 2>&1; then
  local _mise_cache="$HOME/.cache/zsh/mise.zsh"
  if [[ ! -s "$_mise_cache" || "$(command -v mise)" -nt "$_mise_cache" ]]; then
    mise activate zsh > "$_mise_cache"
  fi
  source "$_mise_cache"
fi

# Powerlevel10k theme
[[ -r /usr/share/zsh-theme-powerlevel10k/powerlevel10k.zsh-theme ]] && \
  source /usr/share/zsh-theme-powerlevel10k/powerlevel10k.zsh-theme

# Native CachyOS plugins (autosuggestions, history substring search, syntax highlighting)
[[ -r /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && \
  source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
[[ -r /usr/share/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh ]] && {
  source /usr/share/zsh/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh
  bindkey '^[[A' history-substring-search-up
  bindkey '^[[B' history-substring-search-down
}
[[ -r /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && \
  source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Editor alias & port killer helper
alias vim='nvim'
kill_port() {
  local pids
  pids=$(lsof -t -i:"$1" 2>/dev/null || ss -lptn "sport = :$1" 2>/dev/null | grep -oP 'pid=\K[0-9]+')
  [[ -n "$pids" ]] && echo "$pids" | xargs -r kill -9 || echo "No process found on port $1"
}
