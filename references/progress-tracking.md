# 📋 Progress tracking

Two files at the project root are the team's memory. Any AI, any session, any person can open them and know where the project stands.

| File | Answers | Updated |
|---|---|---|
| `PROGRESS.md` | "What can this project do now? What's next? What's broken?" | Every pipeline run (Phase 6) |
| `CHANGELOG.md` | "What changed, and when?" | Every pipeline run that changes code |

Templates: [../templates/PROGRESS.md](../templates/PROGRESS.md), [../templates/CHANGELOG.md](../templates/CHANGELOG.md).

## PROGRESS.md rules
- Write features **in user words**, not code words. ✅ "Users can sign in with Google", not ✅ "Added OAuthProvider component".
- Every ✅ item was tested. Add the date: `(2026-12-16)`.
- 🚧 In progress items say what is left.
- 📋 Planned items come from `/wavy-team plan`, from the user, or from the Reviewer's deferred findings.
- 🐞 Known issues list severity and where.
- Keep the "Tech stack" and "How to run" sections short and correct.
- Never delete history. Move items between sections.

## CHANGELOG.md rules
- Format: [Keep a Changelog](https://keepachangelog.com/). New entries go under `## [Unreleased]`.
- Groups: **Added**, **Changed**, **Fixed**, **Security**, **Removed**.
- One line per change, user words, newest first.
- When the user tags a release, rename `[Unreleased]` to `[x.y.z] - YYYY-MM-DD` and start a new `[Unreleased]`.

## `/wavy-team sync` (build the checklist from an existing project)
Use when `PROGRESS.md` is missing or stale.
1. **Git history**: `git log --pretty=format:"%h %ad %s" --date=short -100`. Group commits by feature (`feat:` → Done, `fix:` → Fixed).
2. **Code scan**: list routes / pages (`app/**/page.tsx`, `pages/`, FastAPI routers, MCP tools), DB tables (migrations, schema files), integrations (env vars in `.env.example`).
3. **Tests**: which features have tests and whether they pass right now.
4. **Leftovers**: `grep -rn "TODO\|FIXME\|HACK"` → Planned or Known issues.
5. Write `PROGRESS.md`. Mark a feature ✅ only if the code exists **and** it builds or has a passing test; otherwise 🚧 with "not verified".
6. Back-fill `CHANGELOG.md` from git history by date, grouped by type.
7. Show the user the `status` view and ask nothing unless something is ambiguous.

## `/wavy-team status`
Read `PROGRESS.md`, `CHANGELOG.md` and `git log --oneline -10`. Print the status format from SKILL.md. Count items per section. If `PROGRESS.md` is older than the last 5 commits, say so and offer `sync`.
