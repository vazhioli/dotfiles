# New-Laptop Restore Guide

## Prerequisites
1. Fresh **CachyOS KDE Plasma 6 (Wayland)** installation.
2. Copy your SSH key (`~/.ssh/gh_vazhioli`) and `~/.ssh/config` (`vazhioli-github` host alias), or clone over HTTPS.

## Step 1 — Clone & Run Full Bootstrap

```bash
git clone git@vazhioli-github:vazhioli/dotfiles.git ~/dotfiles
cd ~/dotfiles
./scripts/restore.sh
```

What `restore.sh` automates:
1. Ranks fastest CachyOS & Arch mirrors (`cachyos-rate-mirrors`).
2. Installs GNU `stow`, all explicit repo packages (`manifests/pacman-explicit-repo.txt`), and AUR packages (`manifests/pacman-aur.txt`, including `inputactions-kwin` & `inputactions-ctl`).
3. Downloads & installs fresh `Inter` font, `JetBrainsMono Nerd Font`, `Papirus-Dark` + `Catppuccin Mocha Lavender` folders, and `Catppuccin Mocha Lavender` cursors.
4. Installs `Vicinae` launcher (`~/.local/opt/vicinae`) and static CLI tools (`zoxide`, `yazi`, `lazydocker`, `dust`, `procs`, `glow`).
5. Links all Stow packages into `$HOME` via `./scripts/link.sh`.
6. Restores mutable KDE Plasma/KWin `*rc` files and DBeaver theme prefs from `kde-state/`.
7. Reinstalls VS Code extensions, enables user systemd services (`vicinae`, `omarchy-shortcuts`, `cachyos-setup-backup.timer`), and applies Midnight Glass live.

> **Dotfiles-only restore** (skipping pacman/paru/VS Code extension installs):
> ```bash
> ./scripts/restore.sh --skip-packages
> ```

## Step 2 — Restore Local-Only Secrets
Copy your private `~/.config/zsh/local.zsh` (from your offline `~/Backup/cachyos-setup/` archive or password manager) and lock permissions:
```bash
chmod 600 ~/.config/zsh/local.zsh
```

## Step 3 — Recommended System Performance Tweaks (Once Per Machine)
Enable automatic pacman cache cleanup, TCP BBR congestion control, and ThinkPad battery thresholds (`75%–80%`):
```bash
sudo systemctl enable --now paccache.timer && \
printf 'net.core.default_qdisc=fq\nnet.ipv4.tcp_congestion_control=bbr\n' | sudo tee /etc/sysctl.d/99-bbr.conf >/dev/null && \
sudo sysctl --system >/dev/null
```
For ThinkPad battery longevity, set **Start 75% / Stop 80%** in **System Settings → Power Management → Advanced Power Settings**.

## Step 4 — Apply Antigravity Theme
Open **Antigravity → Settings → Appearance → Themes** (or the `midnight-glass-mocha` plugin card) and click **Apply**.

## Step 5 — Log Out & Back In
Log out and back in once so Wayland, KWin `kwin_gestures`, fonts, and cursors apply across every application.
