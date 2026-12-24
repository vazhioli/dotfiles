# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Core fast native Zsh engine
[[ -f "$HOME/.config/zsh/fast-init.zsh" ]] && source "$HOME/.config/zsh/fast-init.zsh"

# Runtime & tool paths
export EDITOR="nvim"
export NODE_OPTIONS="--max_old_space_size=8192"
[[ -d "$HOME/.bun" ]] && export BUN_INSTALL="$HOME/.bun" && export PATH="$BUN_INSTALL/bin:$PATH"
[[ -d "$HOME/go/bin" ]] && export PATH="$HOME/go/bin:$PATH"
[[ -d "$HOME/.encore/bin" ]] && export PATH="$HOME/.encore/bin:$PATH"

# Powerlevel10k + Midnight Glass (Catppuccin Mocha) theme & CLI polish
[[ -f "$HOME/.p10k.zsh" ]] && source "$HOME/.p10k.zsh"
[[ -f "$HOME/.config/zsh/midnight-glass-p10k.zsh" ]] && source "$HOME/.config/zsh/midnight-glass-p10k.zsh"
[[ -f "$HOME/.config/zsh/midnight-glass.zsh" ]] && source "$HOME/.config/zsh/midnight-glass.zsh"

# Machine-local secrets, tokens, and work configs (untracked, chmod 600)
if [[ -r "$HOME/.config/zsh/local.zsh" ]]; then
  source "$HOME/.config/zsh/local.zsh"
fi
if [[ -r "$HOME/.config/zsh/work.zsh" ]]; then
  source "$HOME/.config/zsh/work.zsh"
fi
true
