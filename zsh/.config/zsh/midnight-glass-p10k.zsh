# Midnight Glass (Catppuccin Mocha) Powerlevel10k Overrides
# Sourced right after ~/.p10k.zsh

typeset -g POWERLEVEL9K_MODE=nerdfont-v3
typeset -g POWERLEVEL9K_PROMPT_ADD_NEWLINE=true

# Clean, modern 2-line layout with OS glyph, folder, git, runtimes, duration & subtle clock
typeset -g POWERLEVEL9K_LEFT_PROMPT_ELEMENTS=(
  os_icon
  dir
  vcs
  newline
  prompt_char
)

typeset -g POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS=(
  status
  command_execution_time
  background_jobs
  direnv
  virtualenv
  pyenv
  node_version
  bun_version
  rust_version
  go_version
  kubecontext
  context
  time
)

# Subtle dotted right-frame / minimal clean separators
typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_CHAR='·'
typeset -g POWERLEVEL9K_MULTILINE_FIRST_PROMPT_GAP_FOREGROUND='#313244'

# OS Icon (CachyOS / Arch in luminous Lavender)
typeset -g POWERLEVEL9K_OS_ICON_FOREGROUND='#b4befe'
typeset -g POWERLEVEL9K_OS_ICON_CONTENT_EXPANSION=''

# Directory (Sapphire / Lavender Catppuccin Mocha)
typeset -g POWERLEVEL9K_DIR_FOREGROUND='#89b4fa'
typeset -g POWERLEVEL9K_DIR_SHORTENED_FOREGROUND='#7f849c'
typeset -g POWERLEVEL9K_DIR_ANCHOR_FOREGROUND='#b4befe'
typeset -g POWERLEVEL9K_DIR_ANCHOR_BOLD=true
typeset -g POWERLEVEL9K_SHORTEN_STRATEGY=truncate_to_unique
typeset -g POWERLEVEL9K_DIR_MAX_LENGTH=60

# Prompt Character (Lavender on OK, Rose-Red on Error, Teal in vi-cmd)
typeset -g POWERLEVEL9K_PROMPT_CHAR_OK_VIINS_FOREGROUND='#b4befe'
typeset -g POWERLEVEL9K_PROMPT_CHAR_OK_VICMD_FOREGROUND='#94e2d5'
typeset -g POWERLEVEL9K_PROMPT_CHAR_OK_VIVIS_FOREGROUND='#cba6f7'
typeset -g POWERLEVEL9K_PROMPT_CHAR_OK_VIOWR_FOREGROUND='#f9e2af'
typeset -g POWERLEVEL9K_PROMPT_CHAR_ERROR_{VIINS,VICMD,VIVIS,VIOWR}_FOREGROUND='#f38ba8'
typeset -g POWERLEVEL9K_PROMPT_CHAR_OK_VIINS_CONTENT_EXPANSION='❯'
typeset -g POWERLEVEL9K_PROMPT_CHAR_ERROR_VIINS_CONTENT_EXPANSION='❯'

# Git / VCS (Mauve branch, Green clean, Yellow/Peach dirty, Sky untracked)
typeset -g POWERLEVEL9K_VCS_CLEAN_FOREGROUND='#a6e3a1'
typeset -g POWERLEVEL9K_VCS_MODIFIED_FOREGROUND='#f9e2af'
typeset -g POWERLEVEL9K_VCS_UNTRACKED_FOREGROUND='#89dceb'
typeset -g POWERLEVEL9K_VCS_CONFLICTED_FOREGROUND='#f38ba8'
typeset -g POWERLEVEL9K_VCS_LOADING_FOREGROUND='#6c7086'
typeset -g POWERLEVEL9K_VCS_BRANCH_ICON=' '
typeset -g POWERLEVEL9K_VCS_VISUAL_IDENTIFIER_COLOR='#cba6f7'

# Status & Execution Time
typeset -g POWERLEVEL9K_STATUS_OK=false
typeset -g POWERLEVEL9K_STATUS_ERROR=true
typeset -g POWERLEVEL9K_STATUS_ERROR_FOREGROUND='#f38ba8'
typeset -g POWERLEVEL9K_STATUS_ERROR_SIGNAL_FOREGROUND='#f38ba8'
typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_THRESHOLD=2
typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_FOREGROUND='#fab387'
typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_PREFIX='󱎫 '

# Languages & Contexts (only shown when relevant)
typeset -g POWERLEVEL9K_NODE_VERSION_FOREGROUND='#a6e3a1'
typeset -g POWERLEVEL9K_NODE_VERSION_PROJECT_ONLY=true
typeset -g POWERLEVEL9K_VIRTUALENV_FOREGROUND='#f9e2af'
typeset -g POWERLEVEL9K_PYENV_FOREGROUND='#f9e2af'
typeset -g POWERLEVEL9K_RUST_VERSION_FOREGROUND='#fab387'
typeset -g POWERLEVEL9K_GO_VERSION_FOREGROUND='#89dceb'
typeset -g POWERLEVEL9K_KUBECONTEXT_DEFAULT_FOREGROUND='#cba6f7'
typeset -g POWERLEVEL9K_BACKGROUND_JOBS_FOREGROUND='#cba6f7'

# Right-aligned subtle muted clock
typeset -g POWERLEVEL9K_TIME_FOREGROUND='#6c7086'
typeset -g POWERLEVEL9K_TIME_FORMAT='%D{%H:%M}'
typeset -g POWERLEVEL9K_TIME_PREFIX='󰥔 '

# Reload p10k so overrides take effect immediately
(( ! $+functions[p10k] )) || p10k reload
