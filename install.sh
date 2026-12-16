#!/usr/bin/env bash
# Install wavy-team.
#   bash install.sh                 -> Claude Code, all projects (~/.claude/skills/wavy-team)
#   bash install.sh --project       -> this project only (./.claude/skills/wavy-team)
#   bash install.sh --hooks [dir]   -> install git hooks (pre-push) into a repo (default: .)
#   bash install.sh --zip           -> build wavy-team.zip for claude.ai upload
set -euo pipefail
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mode="user"; hooks_dir=""
case "${1:-}" in
  --project) mode="project" ;;
  --hooks) mode="hooks"; hooks_dir="${2:-.}" ;;
  --zip) mode="zip" ;;
  "" ) ;;
  *) echo "Unknown option: $1"; exit 2 ;;
esac

if [[ "$mode" == "hooks" ]]; then
  [[ -d "$hooks_dir/.git" ]] || { echo "Not a git repo: $hooks_dir"; exit 1; }
  install -m 755 "$SRC/tools/pre-push.sh" "$hooks_dir/.git/hooks/pre-push"
  echo "Installed pre-push hook in $hooks_dir/.git/hooks/pre-push"; exit 0
fi

if [[ "$mode" == "zip" ]]; then
  command -v zip >/dev/null || { echo "zip not found"; exit 1; }
  (cd "$SRC/.." && zip -r "$SRC/wavy-team.zip" "$(basename "$SRC")" -x "*/.git/*" "*/SKILL.md.bak" "*/wavy-team.zip" >/dev/null)
  echo "Built $SRC/wavy-team.zip (upload at claude.ai > Settings > Capabilities > Skills)"; exit 0
fi

if [[ "$mode" == "project" ]]; then dest="./.claude/skills/wavy-team"; else dest="$HOME/.claude/skills/wavy-team"; fi
if [[ "$SRC" -ef "$dest" ]]; then echo "Already installed at $dest"; exit 0; fi
if [[ -e "$dest" ]]; then
  bakroot="$(dirname "$(dirname "$dest")")/skills-backup"; mkdir -p "$bakroot"; bak="$bakroot/wavy-team.bak-$(date +%Y%m%d-%H%M%S)"; cp -R "$dest" "$bak"; echo "Backed up old copy to $bak"
fi
mkdir -p "$dest"
for p in SKILL.md LICENSE references scripts templates tools; do
  if [[ -d "$SRC/$p" ]]; then mkdir -p "$dest/$p"; cp -R "$SRC/$p/." "$dest/$p/"; else cp "$SRC/$p" "$dest/"; fi
done
chmod +x "$dest"/tools/*.sh "$dest"/scripts/*.sh 2>/dev/null || true
echo "Installed to $dest. Restart Claude, then type: /wavy-team status"
