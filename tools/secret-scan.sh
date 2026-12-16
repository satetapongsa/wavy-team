#!/usr/bin/env bash
# wavy-team hook: pre-commit
# Blocks a commit when staged changes contain secrets (API keys, tokens, private keys), .env files,
# or newly added AI-tool files (.claude/, CLAUDE.md, .cursor/, AGENTS.md, GEMINI.md, .wavy-team/ ...).
# Allow AI-tool files once on purpose:  WAVY_ALLOW_AI_FILES=1 git commit ...
#   As a git hook:  .git/hooks/pre-commit
#   By hand:        bash secret-scan.sh           (scans staged changes)
#                   bash secret-scan.sh --all     (scans every tracked file)
# Skip once, only if you are sure it is a false alarm:  git commit --no-verify
set -uo pipefail

git rev-parse --git-dir >/dev/null 2>&1 || { echo "[wavy-team] not a git repository" >&2; exit 2; }

PATTERNS=(
  'sk-(proj-|ant-)?[A-Za-z0-9_-]{20,}'          # OpenAI / Anthropic
  'ghp_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|gho_[A-Za-z0-9]{30,}'   # GitHub
  'AKIA[0-9A-Z]{16}'                             # AWS access key
  'AIza[0-9A-Za-z_-]{35}'                        # Google API key
  'xox[abprs]-[A-Za-z0-9-]{10,}'                 # Slack
  'sk_live_[A-Za-z0-9]{20,}|rk_live_[A-Za-z0-9]{20,}'   # Stripe live
  '-----BEGIN ([A-Z]+ )?PRIVATE KEY-----'        # private keys
  'eyJ[A-Za-z0-9_-]{20,}\.eyJ[A-Za-z0-9_-]{20,}\.[A-Za-z0-9_-]{10,}'   # JWT (e.g. Supabase service_role)
  'postgres(ql)?://[^:@/[:space:]]+:[^@/[:space:]]{6,}@'                # DB URL with password (Neon, Supabase)
  '(api[_-]?key|secret|password|passwd|token)["'"'"']?[[:space:]]*[:=][[:space:]]*["'"'"'][A-Za-z0-9_/+=.-]{16,}["'"'"']'
)
REGEX="$(IFS='|'; echo "${PATTERNS[*]}")"

found=0

# 1) .env-style files must never be committed (.env.example is fine)
if [[ "${1:-}" == "--all" ]]; then
  files="$(git ls-files)"
else
  files="$(git diff --cached --name-only --diff-filter=ACM)"
fi
while IFS= read -r f; do
  [[ -z "$f" ]] && continue
  base="$(basename "$f")"
  if [[ "$base" =~ ^\.env(\..+)?$ && ! "$base" =~ \.(example|sample|template)$ ]] \
     || [[ "$base" =~ \.(pem|key|p12|pfx)$ ]] || [[ "$base" == "credentials.json" ]] || [[ "$base" =~ ^service-account.*\.json$ ]]; then
    echo "[wavy-team] 🔴 secret file staged: $f" >&2
    found=1
  fi
done <<< "$files"

# 1b) AI-tool files must not enter the history (new files only; already tracked ones are left alone)
AI_PATHS='(^|/)(\.claude/|CLAUDE\.md$|\.cursor/|\.cursorrules$|\.windsurf/|\.windsurfrules$|AGENTS\.md$|GEMINI\.md$|\.gemini/|\.codex/|\.aider|\.github/copilot-instructions\.md$|\.wavy-team/)'
if [[ "${1:-}" != "--all" && -z "${WAVY_ALLOW_AI_FILES:-}" ]]; then
  ai_files="$(git diff --cached --name-only --diff-filter=A | grep -E "$AI_PATHS" || true)"
  if [[ -n "$ai_files" ]]; then
    echo "[wavy-team] 🔴 AI-tool files staged (keep them out of your history):" >&2
    echo "$ai_files" | sed 's/^/  /' >&2
    echo "[wavy-team]    Unstage: git restore --staged <file>   Keep on purpose: WAVY_ALLOW_AI_FILES=1 git commit ..." >&2
    found=1
  fi
fi

# 2) secret-looking values in added lines
if [[ "${1:-}" == "--all" ]]; then
  hits="$(git grep -nIE "$REGEX" -- . ':!*.lock' ':!package-lock.json' 2>/dev/null || true)"
else
  hits="$(git diff --cached -U0 --no-color -- . ':!*.lock' ':!package-lock.json' \
    | awk '/^\+\+\+ /{file=substr($0,7); next} /^\+/{print file": "substr($0,2)}' \
    | grep -E "$REGEX" || true)"
fi
if [[ -n "$hits" ]]; then
  echo "[wavy-team] 🔴 possible secrets in staged changes:" >&2
  echo "$hits" | sed -E 's/(.{0,80}).*/  \1.../' >&2
  found=1
fi

if [[ "$found" -eq 1 ]]; then
  cat >&2 <<'MSG'
[wavy-team] Commit blocked. Move secrets to .env (listed in .gitignore) and read them from environment variables.
            AI-tool files: list them in .git/info/exclude so git ignores them on this machine only.
            Unstage a file with:  git restore --staged <file>
            If a real key was ever pushed, rotate (regenerate) it at the provider now.
MSG
  exit 1
fi
exit 0
