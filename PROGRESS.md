# 📊 Wavy Team: Progress

> Last updated: 2026-12-16

**What it is:** a dev-team skill (Lead, Engineer, QA, Reviewer) that tracks project progress and makes clean commits; the user runs the push.

## ✅ Done
- [x] Team pipeline: plan, build, test, review, fix, record, commit (2026-12-16)
- [x] Role guides: engineer, qa-tester, code-reviewer, progress-tracking (2026-12-16)
- [x] Git safety tools: secret-scan, strip-ai-trailers, pre-push hook, push-command, preflight (2026-12-16)
- [x] PROGRESS / CHANGELOG templates (2026-12-16)
- [x] Installers for bash and PowerShell, zip build for claude.ai (2026-12-16)
- [x] Bilingual README and two examples (2026-12-16)
- [x] CI check for SKILL.md, scripts and links (2026-12-16)
- [x] Installed v1.3.0 on this machine (2026-12-16)
- [x] Auto-sync installed skill after each commit (local post-commit hook) (2026-12-16)

## 🚧 In progress
- [ ] Publish to GitHub (user runs the push)

## 📋 Planned
- [ ] Try `/wavy-team audit` on a real web project
- [ ] Test `install.sh --zip` on a machine with `zip`
- [ ] Add a CI run confirming the hook blocks agent pushes

## 🐞 Known issues
- Agent detection in the pre-push hook relies on env vars, not a 100% guarantee (low)
