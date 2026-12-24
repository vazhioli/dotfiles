# Backup Guide & Secrets Policy

## Zero-Secrets Policy

This repository **never** stores API keys, personal access tokens, SSH private keys, database credentials, or private server IP addresses.

- All private shell variables, tokens, and personal SSH helpers live exclusively in **`~/.config/zsh/local.zsh`** (`chmod 600`), which is explicitly listed in `.gitignore`.
- A Git pre-commit hook runs [`scripts/secret-scan.sh`](../scripts/secret-scan.sh) before every commit to block accidental leaks (`sk-*`, `ghp_*`, `AKIA*`, private keys, `local.zsh`, `work.zsh`, etc.).
- DBeaver backups include **only** UI/SQL syntax theme preferences (`org.eclipse.ui.*`), never database connections or credentials.
- `gwenviewrc` is automatically stripped of `[Recent Files]` before syncing.

## Two-Layer Backup Strategy

### 1. Automated Weekly Local Backup (Includes Private `local.zsh`)
A systemd user timer (`cachyos-setup-backup.timer`) runs **`backup-cachyos-setup`** every **Sunday at 21:00** (`Persistent=true`, catches up on wake/boot if missed):
- Writes to `~/Backup/cachyos-setup/` (`chmod 700`, local machine only).
- Keeps a live mirror in `latest/` and the **8 newest** `.tar.zst` archives (~1 MB each) in `archives/`.
- Safely includes `~/.config/zsh/local.zsh` so your private offline backup is 100% complete.

Check timer status anytime:
```bash
systemctl --user list-timers cachyos-setup-backup.timer
```

### 2. Syncing Public Changes to This GitHub Repo
Run from `~/dotfiles`:

```bash
# Refresh manifests + sanitized kde-state + secret scan + local archive
./scripts/backup.sh

# Same as above, plus git commit & push to origin/main
./scripts/backup.sh --push
```

Because Stow packages (`zsh`, `git`, `cli`, `editors`, `vicinae`, `inputactions`, `kde`, `antigravity`) are symlinked directly from `~/dotfiles` into `$HOME`, edits you make to those configs are tracked automatically!
