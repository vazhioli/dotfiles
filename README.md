# Midnight Glass Dotfiles (CachyOS · KDE Plasma 6)

Personal GNU Stow–structured dotfiles, custom **Midnight Glass (Catppuccin Mocha)** desktop theme, Omarchy-style keybindings, native 3-finger Wayland gestures, blazing-fast Zsh, and automated weekly backup & new-laptop restore scripts.

## Highlights

- **Aesthetic**: Custom **Midnight Glass (Catppuccin Mocha)** palette (`#1e1e2e` Base, `#181825` Mantle, `#b4befe` Lavender, `#cba6f7` Mauve), translucent frosted Plasma 6.8 panels (`28px` slim floating top bar + `56px` dodge-windows floating dock), bespoke 4-tile launcher icon, custom wallpapers, `Inter` + `JetBrainsMono Nerd Font`, `Papirus-Dark` (Catppuccin Mocha Lavender folders), and `Catppuccin Mocha Lavender` cursors.
- **Launcher**: **Vicinae** (`Meta + Space`) styled in frosted Midnight Glass Mocha (Wayland `layer_shell`, clipboard history, file search, calculator, Raycast extensions).
- **Workflow & Gestures**: Full **Omarchy** keyboard muscle memory via a lightweight native KGlobalAccel D-Bus daemon (`Meta + Enter` terminal, `Meta + Shift + Enter` browser, `Meta + W` close, `Meta + 1..5` workspaces, `Meta + K` live cheatsheet) + native C++ **InputActions** trackpad gestures (instant 3-finger swipe up/down for Overview, 3-finger pinch for desktop, 4-finger tap for Vicinae).
- **Terminal & CLI (~150ms Zsh)**: Native zero-OMZ Zsh + Powerlevel10k Midnight Glass prompt, `eza`, `bat` (+ Mocha `man` pages), `fzf`, `zoxide`, `yazi`, `lazygit` + `delta`, `lazydocker`, `btop`, `fastfetch`, `dust`, `duf`, `procs`, `glow`, `micro`.
- **Apps Themed**: Konsole, Dolphin, Kate/KWrite (custom syntax theme), Gwenview, Spectacle, Haruna, VS Code, Zed, DBeaver, and an Antigravity UI theme plugin.

## Repository Layout (GNU Stow Packages)

| Directory | Type | What It Manages |
|---|---|---|
| `zsh/` | Stow package | `~/.zshrc`, `~/.p10k.zsh`, `~/.config/zsh/{fast-init,midnight-glass,midnight-glass-p10k}.zsh` |
| `git/` | Stow package | `~/.gitconfig` (Catppuccin Mocha `delta` diff theme) |
| `cli/` | Stow package | `fastfetch`, `btop`, `bat`, `lazygit`, `yazi`, `micro` |
| `editors/` | Stow package | VS Code `settings.json`, Zed settings + theme, `chrome-flags.conf`, `code-flags.conf` |
| `vicinae/` | Stow package | Vicinae config, Midnight Glass Mocha theme, desktop entry & systemd service |
| `inputactions/` | Stow package | Native C++ KWin touchpad gestures (`config.yaml`) |
| `kde/` | Stow package | Color scheme, frosted Plasma theme, Konsole/Kate themes, wallpapers, scripts, systemd units |
| `antigravity/` | Stow package | Antigravity Midnight Glass Mocha UI theme plugin |
| `kde-state/` | State snapshot | Sanitized mutable KDE `*rc` & DBeaver theme prefs (copied on restore so KConfig never breaks symlinks) |
| `manifests/` | Manifests | Explicit `pacman`, AUR, VS Code extension, and systemd user unit lists |
| `scripts/` | Automation | `link.sh`, `backup.sh`, `restore.sh`, `secret-scan.sh` |

## Quick Start (New CachyOS KDE Laptop)

```bash
git clone git@vazhioli-github:vazhioli/dotfiles.git ~/dotfiles
cd ~/dotfiles
./scripts/restore.sh
```

Or link dotfiles only (with GNU Stow or the built-in fallback):
```bash
./scripts/link.sh
```

## Documentation

- [docs/RESTORE.md](docs/RESTORE.md) — Full step-by-step new laptop setup & optional system performance tweaks
- [docs/BACKUP.md](docs/BACKUP.md) — Weekly automated backups, Git sync, and strict zero-secrets policy
- [docs/SHORTCUTS.md](docs/SHORTCUTS.md) — Complete Omarchy keybindings & trackpad gestures reference
