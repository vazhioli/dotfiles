# Midnight Glass (Catppuccin Mocha) CLI & Shell Polish

# Modern eza directory listings with Nerd Font icons
if command -v eza >/dev/null 2>&1; then
  alias ls='eza --icons=auto --group-directories-first'
  alias ll='eza -lh --icons=auto --group-directories-first --git'
  alias la='eza -lah --icons=auto --group-directories-first --git'
  alias lt='eza --tree --level=2 --icons=auto --group-directories-first'
  alias lta='eza --tree --level=3 -a --icons=auto --group-directories-first'
fi

# Catppuccin Mocha syntax-highlighted man pages via bat
if command -v bat >/dev/null 2>&1; then
  export BAT_THEME="Catppuccin Mocha"
  export MANPAGER="sh -c 'col -bx | bat -l man -p'"
  export MANROFFOPT="-c"
fi

# Catppuccin Mocha Midnight Glass FZF palette & rounded UI
export FZF_DEFAULT_OPTS=" \
  --color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8 \
  --color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#b4befe \
  --color=marker:#b4befe,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8 \
  --color=selected-bg:#45475a,border:#45475a,label:#b4befe \
  --border=rounded --height=45% --layout=reverse --margin=1 --padding=1 \
  --prompt='❯ ' --pointer='▸' --marker='✓'"

# Zsh syntax highlighting Catppuccin Mocha harmony (if zsh-syntax-highlighting is loaded by CachyOS)
if (( ${+ZSH_HIGHLIGHT_STYLES} )); then
  ZSH_HIGHLIGHT_STYLES[default]='fg=#cdd6f4'
  ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#f38ba8'
  ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#cba6f7'
  ZSH_HIGHLIGHT_STYLES[alias]='fg=#a6e3a1'
  ZSH_HIGHLIGHT_STYLES[builtin]='fg=#a6e3a1'
  ZSH_HIGHLIGHT_STYLES[function]='fg=#89b4fa'
  ZSH_HIGHLIGHT_STYLES[command]='fg=#a6e3a1'
  ZSH_HIGHLIGHT_STYLES[precommand]='fg=#94e2d5,underline'
  ZSH_HIGHLIGHT_STYLES[path]='fg=#b4befe,underline'
  ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#f9e2af'
  ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#f9e2af'
  ZSH_HIGHLIGHT_STYLES[comment]='fg=#6c7086'
fi
if (( ${+ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE} )); then
  ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#6c7086'
fi
