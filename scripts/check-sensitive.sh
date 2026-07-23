#!/usr/bin/env bash
# Sensitive-data guard (M0 baseline) — blocks secrets / PII / raw audio from the repo.
# Scans git-tracked files only. Exits non-zero on any hit. See CONTRIBUTING.md, D14.
set -uo pipefail

fail=0
# Files we scan: tracked, excluding this script and the allowed example env.
mapfile -t files < <(git ls-files | grep -vE '^(scripts/check-sensitive\.sh|\.env\.example)$')

scan () {
  local label="$1" pattern="$2"
  local hits
  hits=$(printf '%s\n' "${files[@]}" | xargs -r grep -nEI "$pattern" 2>/dev/null || true)
  if [[ -n "$hits" ]]; then
    echo "BLOCKED [$label]:"
    echo "$hits"
    fail=1
  fi
}

# --- secret value patterns ---
scan "aws-access-key-id"   'AKIA[0-9A-Z]{16}'
scan "private-key-block"   'BEGIN (RSA |EC |OPENSSH |DSA )?PRIVATE KEY'
scan "slack-token"         'xox[baprs]-[0-9A-Za-z-]{10,}'
scan "generic-api-secret"  '(api[_-]?key|secret|password|token)[[:space:]]*[:=][[:space:]]*["'"'"']?[A-Za-z0-9/_+=-]{20,}'

# --- PII patterns ---
scan "ssn"                 '\b[0-9]{3}-[0-9]{2}-[0-9]{4}\b'

# --- raw audio committed (voiceprint / meeting recordings) ---
audio=$(git ls-files | grep -iE '\.(wav|mp3|m4a|flac|aac|ogg)$' || true)
if [[ -n "$audio" ]]; then
  echo "BLOCKED [raw-audio]:"; echo "$audio"; fail=1
fi

if [[ $fail -ne 0 ]]; then
  echo ""
  echo "Sensitive-data guard FAILED. Remove the flagged content (never bypass). See CONTRIBUTING.md."
  exit 1
fi
echo "Sensitive-data guard passed: no secrets, PII, or raw audio in tracked files."
