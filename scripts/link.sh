#!/usr/bin/env bash
# Symlink Stow packages into $HOME.
# Uses GNU `stow` automatically when installed; falls back to an exact Stow-compatible Python linker otherwise.
# Usage:
#   ./scripts/link.sh              # Link all packages
#   ./scripts/link.sh zsh cli      # Link specific packages
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEFAULT_PACKAGES=(zsh git cli editors vicinae inputactions voxtype kde)

if [ "$#" -gt 0 ]; then
  PACKAGES=("$@")
else
  PACKAGES=("${DEFAULT_PACKAGES[@]}")
fi

if command -v stow >/dev/null 2>&1; then
  echo "[link] Using GNU Stow -> $HOME"
  for pkg in "${PACKAGES[@]}"; do
    [ -d "$REPO_ROOT/$pkg" ] || continue
    echo "  stow $pkg"
    stow -d "$REPO_ROOT" -t "$HOME" --restow "$pkg"
  done
else
  echo "[link] GNU Stow not installed — using built-in Stow-compatible symlink linker -> $HOME"
  python3 - "$REPO_ROOT" "${PACKAGES[@]}" <<'PYEOF'
import os, sys, shutil, time

repo = sys.argv[1]
pkgs = sys.argv[2:]
home = os.path.expanduser("~")
bak_root = os.path.join(home, ".local/share", f"dotfiles-prelink-backup-{time.strftime('%Y%m%d-%H%M%S')}")
backed_up = False

for pkg in pkgs:
    pkg_dir = os.path.join(repo, pkg)
    if not os.path.isdir(pkg_dir):
        continue
    print(f"  link {pkg}")
    for root, dirs, files in os.walk(pkg_dir):
        rel_dir = os.path.relpath(root, pkg_dir)
        target_dir = home if rel_dir == "." else os.path.join(home, rel_dir)
        os.makedirs(target_dir, exist_ok=True)
        for fname in files:
            src = os.path.join(root, fname)
            dst = os.path.join(target_dir, fname)
            if os.path.islink(dst):
                if os.path.realpath(dst) == os.path.realpath(src):
                    continue
                os.unlink(dst)
            elif os.path.exists(dst):
                # Back up existing regular file before replacing with symlink
                rel_file = os.path.relpath(dst, home)
                bak_dst = os.path.join(bak_root, rel_file)
                os.makedirs(os.path.dirname(bak_dst), exist_ok=True)
                shutil.move(dst, bak_dst)
                backed_up = True
            os.symlink(src, dst)

if backed_up:
    print(f"  (Existing non-symlink files backed up to {bak_root})")
PYEOF
fi

echo "[link] Done!"
