#!/usr/bin/env bash
# wavy-team hook: pre-push
# 1) Blocks pushes started by an AI agent. Only the user pushes, from their own terminal.
# 2) Blocks pushes of commits that still carry AI watermark lines.
# As a git hook:  .git/hooks/pre-push
set -uo pipefail

# --- 1) agent detection (env vars that AI coding tools set in their shells) ---
for v in WAVY_AGENT CLAUDECODE CLAUDE_CODE_ENTRYPOINT AI_AGENT CODEX_SANDBOX CODEX_SANDBOX_NETWORK_DISABLED GEMINI_CLI CURSOR_AGENT; do
  if [[ -n "${!v:-}" ]]; then
    cat >&2 <<MSG
[wavy-team]  Push blocked: this push came from an AI agent (\$$v is set).
            Agents commit; the user pushes. Run the push command yourself in your own terminal.
MSG
    exit 1
  fi
done

# --- 2) watermark check on the commits being pushed ---
AI_LINE='^[[:space:]]*((co-authored-by|generated-by|assisted-by):.*(claude|anthropic|openai|chatgpt|codex|copilot|gemini|cursor|windsurf|devin|aider|noreply@anthropic\.com)|([^[:alnum:][:space:]]{1,4}[[:space:]]*)?generated (with|by) .*(claude|ai|codex|copilot|gemini|cursor)|claude-session:)'
ZERO="0000000000000000000000000000000000000000"
bad=""
while read -r local_ref local_sha remote_ref remote_sha; do
  [[ "$local_sha" == "$ZERO" || "$local_sha" =~ ^0+$ ]] && continue   # branch delete
  if [[ "$remote_sha" =~ ^0+$ ]]; then
    range="$local_sha --not --remotes"       # new branch: only commits not on any remote
  else
    range="$remote_sha..$local_sha"
  fi
  # shellcheck disable=SC2086
  for c in $(git rev-list $range 2>/dev/null); do
    if git log -1 --format=%B "$c" | grep -qiE "$AI_LINE"; then
      bad+="  $(git log -1 --format='%h %s' "$c")"$'\n'
    fi
  done
done

if [[ -n "$bad" ]]; then
  cat >&2 <<MSG
[wavy-team]  Push blocked: these commits still have AI watermark lines:
$bad
            Fix the last commit:   git commit --amend   (delete the AI lines, save)
            Fix older commits:     ask your AI "/wavy-team clean commits" (it rewrites only unpushed commits)
MSG
  exit 1
fi
exit 0
