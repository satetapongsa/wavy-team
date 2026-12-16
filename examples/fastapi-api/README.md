# Example: FastAPI API

Command:
```
/wavy-team add a POST /items endpoint with validation and tests
```
What the team does:
1. **Lead** reads `PROGRESS.md` and plans 3 steps (model, route, tests).
2. **Engineer** writes the Pydantic model and the route, with parameterized queries.
3. **QA** writes `pytest` cases for empty, wrong-type and duplicate input, then runs them.
4. **Reviewer** checks validation, auth and error-detail leaks.
5. Progress Keeper updates `PROGRESS.md` and `CHANGELOG.md`.
6. Commit: `feat(items): add POST /items with validation`.
7. The push command is printed for you to run.
