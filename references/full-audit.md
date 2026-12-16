# Full audit (`/wavy-team audit`)

Run by QA Tester and Code Reviewer as separate roles (sub-agents when available). The Engineer fixes. Never report a pass for something that was not run.

## The 8 areas
| # | Area | What to do | Evidence to show |
|---|---|---|---|
| 1 | Functionality | Walk every page, button, form and function; list each as pass/fail | Test or browser output |
| 2 | Auth and permissions | Login, logout, session expiry; try each role (e.g. manager, employee) against every endpoint and page it should NOT reach | Request and response codes |
| 3 | Database | Create, read, update, delete, search; check constraints, relations, orphans, migrations | Queries and results |
| 4 | Security | Secrets in code, injection, XSS, CSRF, IDOR, CORS, rate limits, file uploads, dependency audit (`npm audit`, `pip-audit`), error leaks | Scan output and findings |
| 5 | Performance | Page load and route change timing (Lighthouse or DevTools), slow queries, N+1, bundle size, a simple load test with several users | Numbers |
| 6 | Code quality | Structure, duplication, dead code, error handling, lint and type check | Tool output |
| 7 | Responsive | Desktop (1440), tablet (768), mobile (375): layout, overflow, tap targets | Screenshots |
| 8 | Automated tests | Unit, integration and end-to-end (Playwright or Cypress for web) where they fit; run them | `X passed, Y failed` |

## Rules
- Anything that could not be run (no browser, no database, no staging) goes under **Not tested**, with the reason.
- Every finding: severity (🔴 Critical, 🟠 High, 🟡 Medium, 🔵 Low), `file:line`, problem, fix.
- Fix without changing existing behaviour: add a regression test first, then fix.
- After fixing, re-run the failed checks and then the whole suite once.
- Stay inside the user's own app and local or staging hosts. Do not attack third-party systems.

## Report format
```
## Audit result
✅ Passed (with evidence): ...
❌ Failed (severity, fix, status after fix): ...
⚪ Not tested (reason): ...
```
