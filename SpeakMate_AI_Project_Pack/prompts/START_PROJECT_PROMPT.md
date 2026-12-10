# Start Project — Prompt for Antigravity

Copy the prompt below into the Antigravity agent after opening the project root.

---

You are the lead engineering agent for SpeakMate AI. First read the root `AGENTS.md`, `README.md`, `PROJECT_STATUS.md`, `DECISIONS.md`, and `docs/ROADMAP.md`.

Do **not** build the whole app yet.

Our immediate task is Stage 0: inspect the existing workspace and development environment. Examine the repository without deleting, overwriting, or reorganizing existing files. Check whether Flutter/Dart, Xcode/iOS simulator, Android SDK/emulator are available. If safe, run read-only diagnostic commands such as `flutter --version`, `dart --version`, and `flutter doctor -v`.

Then give me:
1. A concise description of the current repository state.
2. Toolchain versions and missing components.
3. Any environment or project risks.
4. A minimal, staged plan for Stage 1 only.
5. The exact files you propose to create or modify and why.
6. Acceptance criteria and test commands.

Do not install software, change system settings, add dependencies, create cloud resources, enable billing, expose API keys, deploy, or delete files without asking me first.

Wait for my approval before implementing Stage 1. After each approved task, run relevant checks and update `PROJECT_STATUS.md`. Work on only one small task at a time.
