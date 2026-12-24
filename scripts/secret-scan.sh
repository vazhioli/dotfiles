#!/usr/bin/env bash
# Secret scanner — blocks API keys, tokens, private keys, or local secret files from ever being committed.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

FAILED=0

# 1. Forbid sensitive filenames anywhere in tracked/working tree
FORBIDDEN=$(find . -not -path './.git/*' \( -name "local.zsh" -o -name "work.zsh" -o -name "*.pem" -o -name "*id_rsa*" -o -name "gh_*" -o -name ".env" -o -name ".env.*" \) || true)
if [ -n "$FORBIDDEN" ]; then
  echo "ERROR: Forbidden secret file(s) found inside dotfiles repo:"
  echo "$FORBIDDEN"
  FAILED=1
fi

# 2. Scan all text files for secret token patterns
PATTERN='(sk-proj-|sk-[A-Za-z0-9]{20,}|ghp_[A-Za-z0-9]{20,}|gho_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]+|AKIA[0-9A-Z]{16}|BEGIN (RSA|OPENSSH|EC|DSA) PRIVATE KEY|OPENAI_API_KEY=|HETZNER_AI_INFERENCE_API_KEY=|QUEUE_TOKEN=|alias ghpa=)'

MATCHES=$(grep -rnI -E "$PATTERN" . \
  --exclude-dir=.git \
  --exclude="secret-scan.sh" \
  --exclude="BACKUP.md" \
  --exclude="README.md" 2>/dev/null || true)

if [ -n "$MATCHES" ]; then
  echo "ERROR: Potential secret detected in repository:"
  echo "$MATCHES"
  FAILED=1
fi

if [ "$FAILED" -ne 0 ]; then
  echo "Secret scan FAILED — aborting commit/sync."
  exit 1
fi

echo "Secret scan PASSED (zero secrets or private keys detected)."
