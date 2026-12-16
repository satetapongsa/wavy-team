# Wavy Team

A full dev team in one skill: **Lead, Engineer, QA Tester and Code Reviewer**, plus a progress checklist (`PROGRESS.md` / `CHANGELOG.md`) and clean commits that read as your own work. No AI watermark. You run the push.

## Features
- Pipeline: Plan, Build, Test, Review, Fix, Record, Commit.
- Separate roles: the code is reviewed and tested by someone other than its author (sub-agents when available).
- `PROGRESS.md` / `CHANGELOG.md`: what the project can do now, what is in progress, what is planned, known issues.
- `audit`: an 8-area quality audit (functionality, auth, database, security, performance, code quality, responsive, automated tests).
- Safe Git: your git identity, small Conventional Commits, no `Co-Authored-By` or "Generated with" lines, no force-push.
- **Agents never push.** The skill prints the push command for you. A pre-push hook blocks pushes started by an agent and pushes of commits with AI watermarks or secrets.
- Secret scan before every commit.
- Deep security review and a web discoverability (SEO / AEO / GEO) audit, each as its own command.

## Install

**Claude Code on Windows**
```powershell
powershell -ExecutionPolicy Bypass -File install.ps1
```

**Claude Code on macOS / Linux / Git Bash**
```bash
bash install.sh # all projects
bash install.sh --project # this project only
```

**claude.ai**: build a zip (`bash install.sh --zip` or `install.ps1 -Zip`), then upload it at Settings > Capabilities > Skills.

The installer backs up an existing copy to `~/.claude/skills-backup/`. Restart Claude afterwards.

**Git hook (optional, recommended)**
```bash
bash install.sh --hooks .
```

## Commands
| Command | What it does |
|---|---|
| `/wavy-team <task>` | Full pipeline |
| `/wavy-team status` | Show the project checklist. No code changes |
| `/wavy-team sync` | Rebuild `PROGRESS.md` from code and git history |
| `/wavy-team audit` | 8-area audit, then fix and re-test |
| `/wavy-team security` | Deep security review: attack surface, vulnerability classes, scans, LLM-feature risks |
| `/wavy-team seo` | Discoverability: robots, sitemap, structured data, SEO, AEO, GEO, AI-agent readiness |
| `/wavy-team review` / `test` / `fix <bug>` / `plan <idea>` | Run one role at a time |
| `/wavy-team publish <repo-url>` | Prepare commits and the remote, then print the push command |
| `/wavy-team push` | Check unpushed commits, then print the push command (never pushes) |
| `/wavy-team clean commits` | Remove AI watermark lines from **unpushed** commits only |

## Layout
`SKILL.md` (main) · `references/` (role guides, full audit) · `tools/` (hook, secret scan, push command) · `scripts/preflight.sh` · `templates/` · `examples/` · `install.sh` / `install.ps1`

## Examples
See [examples/](examples/): a FastAPI API and an MCP server.

## Notes
- The agent-push guard checks environment variables that AI tools set. It is not a 100% guarantee.
- Always review the diff before you push.

## License
MIT
