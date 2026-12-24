#!/usr/bin/env bash
# Sync live system state (manifests + sanitized KDE/DBeaver state) into ~/dotfiles
# AND run the private local weekly backup in ~/Backup/cachyos-setup/.
# Usage:
#   ./scripts/backup.sh           # Sync dotfiles + run local weekly archive
#   ./scripts/backup.sh --push    # Also commit & push sanitized dotfiles changes to GitHub
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DO_PUSH=false
for arg in "$@"; do
  [ "$arg" = "--push" ] && DO_PUSH=true
done

echo "[dotfiles-backup] 1/4 Refreshing package & extension manifests..."
mkdir -p "$REPO_ROOT/manifests" "$REPO_ROOT/kde-state/config" "$REPO_ROOT/kde-state/dbeaver"
pacman -Qqen > "$REPO_ROOT/manifests/pacman-explicit-repo.txt" 2>/dev/null || true
pacman -Qqem > "$REPO_ROOT/manifests/pacman-aur.txt" 2>/dev/null || true
command -v code >/dev/null 2>&1 && code --list-extensions > "$REPO_ROOT/manifests/vscode-extensions.txt" 2>/dev/null || true
systemctl --user list-unit-files --state=enabled --no-legend --no-pager > "$REPO_ROOT/manifests/systemd-user-enabled.txt" 2>/dev/null || true

echo "[dotfiles-backup] 2/4 Syncing mutable KDE & DBeaver rc files (sanitized)..."
KDE_RC_FILES=(
  kdeglobals kwinrc kwinrulesrc plasmarc plasmashellrc plasma-org.kde.plasma.desktop-appletsrc
  kglobalshortcutsrc krunnerrc kscreenlockerrc kcminputrc breezerc konsolerc
  dolphinrc katerc kwriterc gwenviewrc spectaclerc kcmfonts
  gtk-3.0/settings.ini gtk-4.0/settings.ini haruna/haruna.conf
)
for f in "${KDE_RC_FILES[@]}"; do
  if [ -f "$HOME/.config/$f" ]; then
    mkdir -p "$REPO_ROOT/kde-state/config/$(dirname "$f")"
    cp "$HOME/.config/$f" "$REPO_ROOT/kde-state/config/$f"
  fi
done

# Sanitize personal recent-file paths from gwenviewrc / katerc
python3 - "$REPO_ROOT/kde-state/config" <<'PYEOF'
import os, re, sys
base = sys.argv[1]
gwen = os.path.join(base, "gwenviewrc")
if os.path.exists(gwen):
    with open(gwen) as f: txt = f.read()
    txt = re.sub(r'\n?\[Recent Files\][^\[]*', '\n', txt)
    with open(gwen, "w") as f: f.write(txt.strip() + "\n")
PYEOF

# Copy ONLY DBeaver theme/editor appearance prefs (NEVER database connection credentials!)
DBEAVER_SRC="$HOME/.local/share/DBeaverData/workspace6/.metadata/.plugins/org.eclipse.core.runtime/.settings"
for pf in org.eclipse.e4.ui.css.swt.theme.prefs org.eclipse.ui.editors.prefs org.eclipse.ui.workbench.prefs; do
  [ -f "$DBEAVER_SRC/$pf" ] && cp "$DBEAVER_SRC/$pf" "$REPO_ROOT/kde-state/dbeaver/$pf"
done

echo "[dotfiles-backup] 3/4 Running strict secret scan..."
"$REPO_ROOT/scripts/secret-scan.sh"

echo "[dotfiles-backup] 4/4 Running private local archive backup..."
if [ -x "$HOME/.local/bin/backup-cachyos-setup" ]; then
  "$HOME/.local/bin/backup-cachyos-setup"
fi

if [ "$DO_PUSH" = true ]; then
  cd "$REPO_ROOT"
  if [ -n "$(git status --porcelain)" ]; then
    git add -A
    git commit -m "chore(backup): weekly snapshot $(date +%Y-%m-%d)"
    git push origin main
    echo "[dotfiles-backup] Committed & pushed to GitHub."
  else
    echo "[dotfiles-backup] Working tree clean — nothing to push."
  fi
fi
