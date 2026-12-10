# Continue Project — Prompt for Antigravity

Copy this prompt when returning to the project in a new Antigravity conversation.

---

Continue SpeakMate AI from the current repository state. Read `AGENTS.md`, `PROJECT_STATUS.md`, `DECISIONS.md`, and only the relevant roadmap/specification documents for the next task.

First inspect the actual code and verify the recorded status. Do not assume the last agent completed everything. Identify the single next task in `PROJECT_STATUS.md` and use the `/next-task` workflow if available.

Before editing, tell me the task, files expected to change, implementation plan, risks, and acceptance checks. Implement only that task after my approval where required. Do not skip ahead, rewrite unrelated code, silently change approved decisions, or install/add paid services without permission.

After implementation, run formatter, static analysis, and relevant tests. Report only checks actually run and their true results. Update `PROJECT_STATUS.md` and `DECISIONS.md` where needed, then recommend exactly one next task.
