# SpeakMate AI — Project Pack

This pack gives Google Antigravity a durable product brief, engineering rules, implementation roadmap, and reusable workflows. It is designed to keep Gemini working **one approved step at a time**, rather than trying to generate the whole app in one prompt.

## What is in this pack?

- `AGENTS.md` — always-on project instructions for Antigravity.
- `PROJECT_STATUS.md` — the single source of truth for the current stage and next task.
- `DECISIONS.md` — decisions made and items that still need validation.
- `docs/PRODUCT_REQUIREMENTS.md` — product vision, audience, features, and MVP boundary.
- `docs/LEARNING_CURRICULUM.md` — CEFR-inspired course and first A1 content plan.
- `docs/DAILY_LESSON_SPEC.md` — daily 25-minute lesson activities.
- `docs/ASSESSMENT_GAMIFICATION.md` — weekly/monthly exams, scoring, XP and ranking.
- `docs/CONTENT_AUDIO_PIPELINE.md` — lesson creation, Bangla QA, audio generation and storage.
- `docs/TECHNICAL_ARCHITECTURE.md` — proposed app/backend/AI architecture.
- `docs/DATA_MODEL_DRAFT.md` — conceptual Supabase data model, not production migrations.
- `docs/QUALITY_PRIVACY_SECURITY.md` — testing, privacy, security and accessibility requirements.
- `docs/ROADMAP.md` — staged build plan and acceptance criteria.
- `.agents/workflows/next-task.md` — repeatable one-task-at-a-time workflow.
- `.agents/workflows/review-content.md` — lesson and translation quality review workflow.
- `prompts/START_PROJECT_PROMPT.md` — first prompt to paste into Antigravity.
- `prompts/CONTINUE_PROJECT_PROMPT.md` — prompt to continue from the project status file.

## How to use it in Antigravity

1. Create a new folder named `speakmate_ai` (or use an existing repository after backing it up).
2. Copy the **contents** of this pack into the project root. The `AGENTS.md` file must be at the root of the workspace, not buried inside another folder.
3. Open that folder as the workspace in Antigravity.
4. Open `prompts/START_PROJECT_PROMPT.md`, copy its prompt, and send it to the Antigravity agent.
5. Review the agent's proposed plan. Ask it to implement only the first approved task.
6. After each task, check the code and test results. Then ask it to continue using `prompts/CONTINUE_PROJECT_PROMPT.md` or run `/next-task` if the workspace workflow is detected.
7. Keep `PROJECT_STATUS.md` and `DECISIONS.md` current. These stop the agent from forgetting what has been completed or silently changing decisions.

## Important: do not start by asking Gemini to build the entire app

Start with repository inspection, Flutter environment checks, architecture confirmation, and a minimal app scaffold. Build and test each vertical slice before adding the next one. Do not connect paid APIs or deploy a backend until the owner has reviewed the architecture and cost implications.

## Antigravity instruction files: what goes where?

- `AGENTS.md`: short, always-on project rules. Antigravity also recognises `GEMINI.md`; this pack uses `AGENTS.md`.
- `docs/*.md`: detailed product and technical specifications. Gemini should read the relevant document for the task rather than loading everything for every change.
- `.agents/workflows/*.md`: reusable multi-step procedures, invoked as `/next-task` or `/review-content` where supported.
- `prompts/*.md`: prompts that you manually paste into the agent chat when starting or resuming work.
- `PROJECT_STATUS.md`: current progress and the next task. Update this after each task.

Antigravity's current documentation describes `AGENTS.md` and `GEMINI.md` as always-on workspace instructions, and `.agents/workflows/` as the location for workspace workflows. See the official links below.

## Official documentation to keep handy

- Antigravity rules: <https://antigravity.google/docs/rules/>
- Antigravity prompting: <https://antigravity.google/docs/learn/prompting/>
- Antigravity customization discovery: <https://antigravity.google/docs/customization-discovery/>
- Antigravity workflows: <https://antigravity.google/docs/ide/workflows/>
- Gemini Live API: <https://ai.google.dev/gemini-api/docs/live>
- Flutter docs: <https://docs.flutter.dev/>
- Supabase Flutter docs: <https://supabase.com/docs/guides/getting-started/quickstarts/flutter>

Product names, API capabilities, package maintenance, prices, free tiers, quotas, and regional availability can change. Verify current official docs when implementing each integration.
