#!/usr/bin/env bash
# wavy-team hook: commit-msg
# Removes AI watermark lines from a commit message, so commits look like the user's own work.
# As a git hook:  .git/hooks/commit-msg  (git passes the message file as $1)
# By hand:        bash strip-ai-trailers.sh <message-file>
# echo "msg" | bash strip-ai-trailers.sh -      (prints the cleaned message)
set -euo pipefail

AI_WORDS='claude|anthropic|openai|chatgpt|gpt-[0-9]|codex|copilot|gemini|cursor|windsurf|devin|aider|cline|jules|amp code|ai agent|ai assistant'

clean() {
  # 1) drop watermark lines  2) drop trailing blank lines
  grep -viE "^[[:space:]]*(co-authored-by|generated-by|assisted-by|signed-off-by):.*(${AI_WORDS}|noreply@anthropic\.com)" \
  | grep -viE "^[[:space:]]*([^[:alnum:][:space:]]{1,4}[[:space:]]*)?(generated|created|written|made)[[:space:]]+(with|by|using)[[:space:]].*(${AI_WORDS})" \
  | grep -viE "^[[:space:]]*(claude-session|ai-session|codex-session):" \
  | grep -viE "^[[:space:]]*https://(claude\.ai/code/session|chatgpt\.com/codex)" \
  | awk '{ lines[NR]=$0 } END { n=NR; while (n>0 && lines[n] ~ /^[[:space:]]*$/) n--; for (i=1;i<=n;i++) print lines[i] }' \
  || true
}

target="${1:-}"
[[ -n "$target" ]] || { echo "usage: $0 <commit-message-file | ->" >&2; exit 2; }

if [[ "$target" == "-" ]]; then
  clean
  exit 0
fi

tmp="$(mktemp)"
clean < "$target" > "$tmp"
if [[ ! -s "$tmp" ]] || ! grep -qvE '^[[:space:]]*(#|$)' "$tmp"; then
  rm -f "$tmp"
  echo "[wavy-team] commit message is empty after removing AI lines. Write a real message." >&2
  exit 1
fi
cat "$tmp" > "$target"
rm -f "$tmp"
