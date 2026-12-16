#!/usr/bin/env bash
# Preflight checks before committing / pushing a project as the user's own work.
#
# Usage:
#   preflight.sh                      scan working tree (tracked + untracked, not ignored)
#   preflight.sh --commits [BASE]     scan outgoing commits BASE..HEAD (all commits if BASE
#                                     is omitted or does not exist)
# Exit code: 0 = no FAIL, 1 = at least one FAIL.

set -u

fails=0
warns=0
fail() { echo "FAIL  $*"; fails=$((fails + 1)); }
warn() { echo "WARN  $*"; warns=$((warns + 1)); }
ok()   { echo "ok    $*"; }

# Paths that belong to AI tools and must never be committed.
AI_PATH_RE='(^|/)(\.claude/|CLAUDE\.md$|CLAUDE\.local\.md$|AGENTS\.md$|GEMINI\.md$|PROMPT[^/]*\.md$|\.cursor/|\.cursorrules$|\.windsurf|\.aider|\.github/copilot-instructions\.md$)'
# Paths that usually hold secrets.
SECRET_PATH_RE='(^|/)(\.env(\..*)?$|.*\.pem$|.*\.key$|.*\.p12$|.*\.pfx$|id_rsa.*|id_ed25519.*|credentials\.json$|service-account.*\.json$|\.npmrc$|\.pypirc$)'
SECRET_OK_RE='\.env\.(example|sample|template)$'
# Text that reveals AI assistance.
AI_TEXT_RE='co-authored-by:.*(claude|anthropic|copilot|gpt|openai)|generated (with|by) .*(claude|chatgpt|copilot|ai)|claude code|noreply@anthropic\.com|claude\.com/claude-code|\banthropic\b|written by (claude|chatgpt|an ai)'

want_name=$(git config --global user.name || true)
want_email=$(git config --global user.email || true)

check_identity() {
  if [ -z "$want_name" ] || [ -z "$want_email" ]; then
    fail "global git user.name / user.email not set"
    return
  fi
  ok "global identity: $want_name <$want_email>"
  if git rev-parse --git-dir >/dev/null 2>&1; then
    local n e
    n=$(git config user.name || true)
    e=$(git config user.email || true)
    [ "$n" = "$want_name" ] || fail "repo user.name '$n' differs from global '$want_name'"
    [ "$e" = "$want_email" ] || fail "repo user.email '$e' differs from global '$want_email'"
  fi
}

check_excludes() {
  local f
  f=$(git config --global core.excludesFile || true)
  if [ -z "$f" ]; then
    fail "git core.excludesFile is not set (AI-tool files are not globally ignored)"
    return
  fi
  f="${f/#\~/$HOME}"
  if [ ! -f "$f" ]; then
    fail "global excludes file '$f' does not exist"
    return
  fi
  local missing=()
  for p in '.claude/' 'CLAUDE.md' 'CLAUDE.local.md' 'AGENTS.md' 'GEMINI.md' 'PROMPT*.md' '.cursor/' '.cursorrules' '.windsurf*' '.aider*'; do
    grep -qxF "$p" "$f" || missing+=("$p")
  done
  if [ ${#missing[@]} -gt 0 ]; then
    warn "global excludes file is missing: ${missing[*]} (add them to $f, not to the project .gitignore)"
  else
    ok "global excludes file covers AI-tool files"
  fi
  if [ -f .gitignore ] && grep -nEi 'claude|agents\.md|gemini\.md|cursor|copilot|aider|windsurf' .gitignore >/dev/null; then
    warn "project .gitignore mentions AI tools (that line is itself a trace):"
    grep -nEi 'claude|agents\.md|gemini\.md|cursor|copilot|aider|windsurf' .gitignore | sed 's/^/        .gitignore:/'
  fi
}

scan_worktree() {
  local files
  if git rev-parse --git-dir >/dev/null 2>&1; then
    files=$(git ls-files -co --exclude-standard)
  else
    files=$(find . -type f -not -path './.git/*' -not -path '*/node_modules/*' | sed 's|^\./||')
  fi
  if [ -z "$files" ]; then
    warn "no files to commit"
    return
  fi

  local hits
  hits=$(printf '%s\n' "$files" | grep -E "$AI_PATH_RE" || true)
  if [ -n "$hits" ]; then
    fail "AI-tool files would be committed (fix the global excludes / git rm --cached):"
    printf '%s\n' "$hits" | sed 's/^/        /'
  else
    ok "no AI-tool files in commit set"
  fi

  hits=$(printf '%s\n' "$files" | grep -E "$SECRET_PATH_RE" | grep -vE "$SECRET_OK_RE" || true)
  if [ -n "$hits" ]; then
    fail "possible secret files would be committed:"
    printf '%s\n' "$hits" | sed 's/^/        /'
  else
    ok "no secret-looking files in commit set"
  fi

  hits=$(printf '%s\n' "$files" | tr '\n' '\0' | xargs -0 grep -IinE \
    '(AKIA[0-9A-Z]{16}|gh[pousr]_[A-Za-z0-9]{36,}|sk-[A-Za-z0-9_-]{20,}|sk-ant-[A-Za-z0-9_-]{20,}|-----BEGIN [A-Z ]*PRIVATE KEY-----|xox[baprs]-[A-Za-z0-9-]{10,})' \
    2>/dev/null | cut -c1-160 || true)
  if [ -n "$hits" ]; then
    fail "possible hard-coded secrets:"
    printf '%s\n' "$hits" | sed 's/^/        /'
  else
    ok "no hard-coded secret patterns found"
  fi

  hits=$(printf '%s\n' "$files" | tr '\n' '\0' | xargs -0 grep -IinE "$AI_TEXT_RE" 2>/dev/null | cut -c1-160 || true)
  if [ -n "$hits" ]; then
    warn "AI mentions in files (rewrite unless they are real product features):"
    printf '%s\n' "$hits" | sed 's/^/        /'
  else
    ok "no AI mentions in files"
  fi
}

scan_commits() {
  local base="${1:-}" range
  if ! git rev-parse --verify -q HEAD >/dev/null; then
    warn "no commits yet"
    return
  fi
  if [ -n "$base" ] && git rev-parse --verify -q "$base" >/dev/null; then
    range="$base..HEAD"
  else
    range="HEAD"
    [ -n "$base" ] && echo "info  '$base' not found - checking all local commits"
  fi
  local shas
  shas=$(git rev-list "$range")
  if [ -z "$shas" ]; then
    ok "no outgoing commits in $range"
    return
  fi
  local count=0 sha an ae cn ce msg files
  for sha in $shas; do
    count=$((count + 1))
    an=$(git log -1 --format=%an "$sha"); ae=$(git log -1 --format=%ae "$sha")
    cn=$(git log -1 --format=%cn "$sha"); ce=$(git log -1 --format=%ce "$sha")
    msg=$(git log -1 --format=%B "$sha")
    short=$(git log -1 --format='%h %s' "$sha")
    [ "$an <$ae>" = "$want_name <$want_email>" ] || fail "$short: author is '$an <$ae>'"
    [ "$cn <$ce>" = "$want_name <$want_email>" ] || fail "$short: committer is '$cn <$ce>'"
    if printf '%s' "$msg" | grep -qiE 'co-authored-by:'; then
      fail "$short: has a Co-Authored-By trailer"
    fi
    if printf '%s' "$msg" | grep -qiE "$AI_TEXT_RE|\bclaude\b|\bchatgpt\b|\bcopilot\b|\bAI[- ](generated|assisted)\b"; then
      fail "$short: commit message mentions AI tooling"
    fi
    files=$(git diff-tree --no-commit-id --name-only -r --root "$sha" | grep -E "$AI_PATH_RE" || true)
    [ -z "$files" ] || fail "$short: adds AI-tool files: $(echo $files)"
  done
  echo "info  checked $count commit(s) in $range"
}

if [ "${1:-}" = "--commits" ]; then
  check_identity
  scan_commits "${2:-}"
else
  check_identity
  check_excludes
  scan_worktree
fi

echo "----"
echo "result: $fails fail, $warns warn"
[ "$fails" -eq 0 ]
