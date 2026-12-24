#!/usr/bin/env bash
# Full new-laptop bootstrapper for vazhioli/dotfiles (CachyOS KDE Plasma 6 — Midnight Glass)
# Usage:
#   ./scripts/restore.sh                 # Full bootstrap (packages + fonts/icons + CLI + Vicinae + Stow + KDE state)
#   ./scripts/restore.sh --skip-packages # Skip pacman/paru/VS Code extension installs
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKIP_PACKAGES=false

for arg in "$@"; do
  case "$arg" in
    --skip-packages) SKIP_PACKAGES=true ;;
    -h|--help) echo "Usage: $0 [--skip-packages]"; exit 0 ;;
  esac
done

echo "============================================================"
echo "  vazhioli/dotfiles — CachyOS KDE Midnight Glass Bootstrap"
echo "============================================================"

# 1. Mirrors, Repo Packages & AUR Packages (including GNU stow & inputactions-kwin)
if [ "$SKIP_PACKAGES" = false ]; then
  echo "[1/7] Ranking mirrors and installing repo + AUR packages..."
  command -v cachyos-rate-mirrors >/dev/null 2>&1 && sudo cachyos-rate-mirrors || true
  if [ -s "$REPO_ROOT/manifests/pacman-explicit-repo.txt" ]; then
    sudo pacman -S --needed --noconfirm stow - < "$REPO_ROOT/manifests/pacman-explicit-repo.txt" || true
  fi
  if [ -s "$REPO_ROOT/manifests/pacman-aur.txt" ] && command -v paru >/dev/null 2>&1; then
    paru -S --needed --noconfirm - < "$REPO_ROOT/manifests/pacman-aur.txt" || true
  fi
else
  echo "[1/7] Skipping pacman/AUR packages (--skip-packages)."
fi

# 2. Fonts, Papirus-Dark (Catppuccin Mocha Lavender), Cursors
echo "[2/7] Installing Inter, JetBrainsMono Nerd Font, Papirus-Dark (Mocha Lavender), and Cursors..."
TMP_SETUP="$(mktemp -d)"
trap 'rm -rf "$TMP_SETUP"' EXIT
mkdir -p "$HOME/.local/share/fonts/Inter" "$HOME/.local/share/fonts/JetBrainsMonoNF" \
         "$HOME/.local/share/icons" "$HOME/.icons" "$HOME/.local/bin"

(
  cd "$TMP_SETUP"
  INTER_URL=$(curl -s https://api.github.com/repos/rsms/inter/releases/latest | grep -o '"browser_download_url": *"[^"]*\.zip"' | head -n1 | cut -d'"' -f4 || true)
  if [ -n "$INTER_URL" ]; then
    curl -sL "$INTER_URL" -o inter.zip && unzip -qo inter.zip -d inter_ex
    find inter_ex \( -name "Inter*.ttf" -o -name "Inter*.otf" \) -exec cp {} "$HOME/.local/share/fonts/Inter/" \;
  fi

  JBM_URL=$(curl -s https://api.github.com/repos/ryanoasis/nerd-fonts/releases/latest | grep -o '"browser_download_url": *"[^"]*JetBrainsMono\.tar\.xz"' | head -n1 | cut -d'"' -f4 || true)
  if [ -n "$JBM_URL" ]; then
    curl -sL "$JBM_URL" -o jbm.tar.xz && tar -xf jbm.tar.xz -C "$HOME/.local/share/fonts/JetBrainsMonoNF" --wildcards "*.ttf"
  fi
  fc-cache -f "$HOME/.local/share/fonts" || true

  CUR_URL=$(curl -s https://api.github.com/repos/catppuccin/cursors/releases/latest | grep -o '"browser_download_url": *"[^"]*catppuccin-mocha-lavender-cursors\.zip"' | head -n1 | cut -d'"' -f4 || true)
  if [ -n "$CUR_URL" ]; then
    curl -sL "$CUR_URL" -o cursors.zip && unzip -qo cursors.zip -d "$HOME/.local/share/icons/"
    ln -sfn "$HOME/.local/share/icons/catppuccin-mocha-lavender-cursors" "$HOME/.icons/catppuccin-mocha-lavender-cursors"
  fi

  curl -sL https://github.com/PapirusDevelopmentTeam/papirus-icon-theme/archive/refs/heads/master.tar.gz -o papirus.tar.gz
  tar -xzf papirus.tar.gz --strip-components=1 -C "$HOME/.local/share/icons" "papirus-icon-theme-master/Papirus" "papirus-icon-theme-master/Papirus-Dark"
  curl -sL https://github.com/catppuccin/papirus-folders/archive/refs/heads/main.tar.gz -o cat-folders.tar.gz
  tar -xzf cat-folders.tar.gz
  cp -r papirus-folders-main/src/* "$HOME/.local/share/icons/Papirus/"
  python3 - <<'PYEOF'
import os, glob
base = os.path.expanduser("~/.local/share/icons/Papirus")
for size_dir in glob.glob(os.path.join(base, "*x*", "places")):
    for entry in os.listdir(size_dir):
        full = os.path.join(size_dir, entry)
        if os.path.islink(full):
            target = os.readlink(full)
            if "blue" in target and target.startswith("folder-"):
                new_t = target.replace("folder-blue", "folder-cat-mocha-lavender")
                if os.path.exists(os.path.join(size_dir, new_t)):
                    os.unlink(full)
                    os.symlink(new_t, full)
PYEOF
  gtk-update-icon-cache -f "$HOME/.local/share/icons/Papirus" 2>/dev/null || true
  gtk-update-icon-cache -f "$HOME/.local/share/icons/Papirus-Dark" 2>/dev/null || true
)

# 3. User-Space CLI Binaries & Vicinae Launcher
echo "[3/7] Installing Vicinae launcher and CLI binaries..."
(
  cd "$TMP_SETUP"
  install_gh_bin() {
    local repo="$1" pattern="$2" binname="$3"
    local url
    url=$(curl -s "https://api.github.com/repos/$repo/releases/latest" \
      | grep -o '"browser_download_url": *"[^"]*"' | cut -d'"' -f4 \
      | grep -E "$pattern" | head -n 1 || true)
    [ -z "$url" ] && return 0
    rm -rf pkg pkg_d && mkdir -p pkg_d
    curl -sL "$url" -o pkg
    case "$url" in
      *.tar.gz|*.tgz) tar -xzf pkg -C pkg_d ;;
      *.tar.xz)       tar -xJf pkg -C pkg_d ;;
      *.zip)          unzip -qo pkg -d pkg_d ;;
    esac
    local found
    found=$(find pkg_d -type f -name "$binname" | head -n 1 || true)
    [ -n "$found" ] && install -m 755 "$found" "$HOME/.local/bin/$binname"
  }
  install_gh_bin "ajeetdsouza/zoxide" "x86_64-unknown-linux-musl\.tar\.gz$" "zoxide"
  install_gh_bin "sxyazi/yazi" "yazi-x86_64-unknown-linux-musl\.zip$" "yazi"
  install_gh_bin "jesseduffield/lazydocker" "Linux_x86_64\.tar\.gz$" "lazydocker"
  install_gh_bin "bootandy/dust" "x86_64-unknown-linux-musl\.tar\.gz$" "dust"
  install_gh_bin "dalance/procs" "x86_64-linux\.zip$" "procs"
  install_gh_bin "charmbracelet/glow" "Linux_x86_64\.tar\.gz$" "glow"

  VIC_URL=$(curl -s "https://api.github.com/repos/vicinaehq/vicinae/releases/latest" \
    | grep -o '"browser_download_url": *"[^"]*Vicinae-x86_64\.AppImage"' | head -n1 | cut -d'"' -f4 || true)
  if [ -n "$VIC_URL" ]; then
    curl -sL "$VIC_URL" -o Vicinae.AppImage && chmod +x Vicinae.AppImage
    ./Vicinae.AppImage --appimage-extract >/dev/null
    mkdir -p "$HOME/.local/opt"
    rm -rf "$HOME/.local/opt/vicinae"
    mv squashfs-root "$HOME/.local/opt/vicinae"
    cat > "$HOME/.local/bin/vicinae" <<'VEOF'
#!/usr/bin/env bash
exec "$HOME/.local/opt/vicinae/AppRun" "$@"
VEOF
    chmod +x "$HOME/.local/bin/vicinae"
  fi
)

# 4. Link all Stow packages cleanly into $HOME
echo "[4/7] Linking Stow packages into $HOME..."
"$REPO_ROOT/scripts/link.sh"

# Copy Antigravity theme plugin as regular files (Antigravity rejects symlinks outside plugin dir for wallpaper assets)
if [ -d "$REPO_ROOT/antigravity/.gemini/config/plugins/midnight-glass-mocha" ]; then
  mkdir -p "$HOME/.gemini/config/plugins"
  rm -rf "$HOME/.gemini/config/plugins/midnight-glass-mocha"
  cp -a "$REPO_ROOT/antigravity/.gemini/config/plugins/midnight-glass-mocha" "$HOME/.gemini/config/plugins/"
fi

# 5. Copy mutable KDE & DBeaver state files (copied, not symlinked, for KConfig atomic writes)
echo "[5/7] Restoring KDE Plasma/KWin and DBeaver theme state..."
if [ -d "$REPO_ROOT/kde-state/config" ]; then
  cp -a "$REPO_ROOT/kde-state/config/." "$HOME/.config/"
fi
if [ -d "$REPO_ROOT/kde-state/dbeaver" ]; then
  DBEAVER_DST="$HOME/.local/share/DBeaverData/workspace6/.metadata/.plugins/org.eclipse.core.runtime/.settings"
  mkdir -p "$DBEAVER_DST"
  cp -a "$REPO_ROOT/kde-state/dbeaver/." "$DBEAVER_DST/"
fi

# 6. VS Code Extensions
if [ "$SKIP_PACKAGES" = false ] && command -v code >/dev/null 2>&1 && [ -s "$REPO_ROOT/manifests/vscode-extensions.txt" ]; then
  echo "[6/7] Installing VS Code extensions..."
  while read -r ext; do
    [ -n "$ext" ] && code --install-extension "$ext" --force >/dev/null 2>&1 || true
  done < "$REPO_ROOT/manifests/vscode-extensions.txt"
else
  echo "[6/7] Skipping VS Code extensions."
fi

# 7. Systemd user services & Plasma live apply
echo "[7/7] Enabling user systemd services and applying Plasma theme..."
systemctl --user daemon-reload || true
for unit in vicinae.service omarchy-shortcuts.service cachyos-setup-backup.timer; do
  systemctl --user enable --now "$unit" 2>/dev/null || true
done

if [ -n "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ]; then
  plasma-apply-colorscheme MidnightGlassMocha 2>/dev/null || true
  plasma-apply-desktoptheme MidnightGlass 2>/dev/null || true
  plasma-apply-cursortheme catppuccin-mocha-lavender-cursors --size 24 2>/dev/null || true
  plasma-apply-wallpaperimage "$HOME/Pictures/Wallpapers/MidnightGlass/CosmicObsidianFjord.jpg" 2>/dev/null || true
  qdbus6 org.kde.KWin /KWin reconfigure 2>/dev/null || true
  systemctl --user restart plasma-plasmashell.service 2>/dev/null || true
fi

echo "============================================================"
echo "  Restore Complete!"
echo "  Reminder: Copy your private ~/.config/zsh/local.zsh manually"
echo "  and log out / back in for full Wayland + KWin effect."
echo "============================================================"
