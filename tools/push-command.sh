#!/usr/bin/env bash
# wavy-team tool: prints the exact command the USER should run to push. It never pushes.
#   bash push-command.sh
set -uo pipefail

git rev-parse --git-dir >/dev/null 2>&1 || { echo "Not a git repository. Run: git init"; exit 2; }

branch="$(git symbolic-ref --short HEAD 2>/dev/null || echo "")"
[[ -n "$branch" ]] || { echo "Detached HEAD. Create a branch first: git switch -c <name>"; exit 2; }

if ! git rev-parse --verify -q HEAD >/dev/null; then
  echo "No commits yet. Commit first, then run this again."
  exit 2
fi

remote="$(git config --get "branch.$branch.remote" 2>/dev/null || true)"
[[ -n "$remote" ]] || remote="$(git remote | head -n1)"

echo "▶️  Run this in your own terminal:"
echo
if [[ -z "$remote" ]]; then
  echo "  # 1) Create an empty repo on https://github.com/new (do not add a README)"
  echo "  # 2) Then:"
  echo "  git remote add origin https://github.com/<your-username>/$(basename "$(git rev-parse --show-toplevel)").git"
  echo "  git push -u origin $branch"
elif git rev-parse --abbrev-ref --symbolic-full-name '@{u}' >/dev/null 2>&1; then
  ahead="$(git rev-list --count '@{u}..HEAD' 2>/dev/null || echo "?")"
  echo "  git push        # $ahead commit(s) to $remote/$branch"
else
  echo "  git push -u $remote $branch"
fi
