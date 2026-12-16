# Example: MCP server

Command:
```
/wavy-team fix the "search" tool returning an error on an empty query
```
What the team does:
1. **Fix**: reproduce with empty input, find the root cause, fix the input validation.
2. **QA**: add regression tests for empty and oversized queries.
3. **Reviewer**: confirm errors do not leak internal details.
4. Commit: `fix(search): reject empty query`.
5. The push command is printed for you to run.
