# Deep security review (`/wavy-team security`)

Run by the Code Reviewer, read-only first. Report findings with severity, `file:line`, exploit scenario, and fix. Fix Critical and High in the same run. Only test the user's own app on local or staging hosts.

## 1. Map the attack surface
List every entry point: routes, API endpoints, webhooks, file uploads, CLI args, background jobs, env vars, third-party callbacks. Mark which are public, which need a login, which need a role.

## 2. Checks by class
| Class | Look for | Typical fix |
|---|---|---|
| Secrets | Keys, tokens, passwords in code, history, `.env` committed, secrets in client bundles or logs | Move to env vars, rotate leaked values, add to ignore file |
| Injection | String-built SQL/NoSQL, shell commands from input, template injection, path traversal | Parameterized queries, argument arrays, allowlists, resolve and check paths |
| XSS | `innerHTML`, `dangerouslySetInnerHTML`, unescaped templates, user-supplied URLs (`javascript:`) | Escape output, sanitize HTML, validate URL schemes, set CSP |
| AuthN | Weak password hashing, no rate limit on login, predictable reset tokens, session fixation, JWT without expiry or with `alg: none` | argon2/bcrypt, rate limits, random single-use tokens, rotate sessions on login |
| AuthZ | Missing role check, IDOR (changing an id returns another user's data), trusting client-sent role or user id | Check ownership and role server-side on every request |
| Sessions and cookies | Missing `Secure`, `HttpOnly`, `SameSite`; tokens in localStorage | Set flags, short lifetimes, server-side revocation |
| CSRF | State-changing routes without token or SameSite protection | CSRF tokens or SameSite=Lax/Strict plus origin check |
| SSRF | Server fetches a URL from user input | Allowlist hosts, block private IP ranges and metadata endpoints |
| Uploads | No type or size limit, served from same origin, executable extensions | Validate magic bytes, size caps, store outside web root, random names |
| CORS and headers | `*` with credentials, reflected origin, missing CSP, HSTS, X-Content-Type-Options, frame protections | Explicit origin allowlist, security headers |
| Database | RLS off (Supabase/Postgres), over-privileged DB user, no backups, destructive migrations | Enable RLS with policies, least-privilege roles |
| Crypto | MD5/SHA1 for passwords, hard-coded IV or key, `Math.random` for tokens | Use platform CSPRNG, vetted libraries |
| Dependencies | Known CVEs, unpinned or abandoned packages, install scripts, typosquats | Run the audit tool, upgrade, remove unused |
| Errors and logs | Stack traces to users, secrets or personal data in logs | Generic errors to clients, redact logs |
| Abuse | No rate limits on signup, search, email or SMS sending, expensive endpoints | Rate limit, quotas, CAPTCHA where needed |
| Infra | Debug mode on, default credentials, open ports, public buckets, permissive IAM | Harden config, least privilege |

## 3. Tools to run when available
- `bash tools/secret-scan.sh --all` (bundled)
- `npm audit` / `pnpm audit` / `pip-audit` / `cargo audit` / `govulncheck`
- `semgrep --config auto` or `bandit` (Python), `eslint-plugin-security`
- `gitleaks detect` or `trufflehog` for history
- Header and TLS check on the running app: `curl -I <url>`

Report each tool as run, not run (not installed), or failed. Never report clean for a tool that did not run.

## 4. AI and LLM features (if the app uses a model)
- Prompt injection: untrusted text (web pages, emails, files, user input) must not be able to trigger tools or change instructions. Separate data from instructions, limit tool permissions, require confirmation for side effects.
- Output handling: treat model output as untrusted input (escape before rendering, validate before running or querying).
- Secrets: API keys server-side only, never in prompts or client code.
- Data exposure: do not send other users' data into a shared context; scope retrieval by user.
- Cost abuse: per-user rate limits and token caps.
- Logging: do not store full prompts containing personal data without need.

## 5. Report
Group by severity (Critical, High, Medium, Low). For each: where, how it is exploited, the fix, and status (fixed and retested / open). End with: tools run, tools not run, areas not covered.
