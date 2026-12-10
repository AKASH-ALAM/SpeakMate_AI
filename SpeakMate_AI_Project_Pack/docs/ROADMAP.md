# Step-by-Step Development Roadmap

Do not run all stages at once. Complete one task, verify it, update `PROJECT_STATUS.md`, then proceed.

## Stage 0 — Repository and environment inspection

Tasks:
1. Inspect the opened workspace and identify existing code or files.
2. Check Flutter/Dart versions and `flutter doctor -v` if available.
3. Check Xcode/iOS simulator and Android SDK/emulator availability.
4. Identify blockers; do not install tools or modify system settings without approval.

Acceptance: verified environment report and a safe minimal scaffold plan.

## Stage 1 — Minimal Flutter foundation

Tasks:
1. Create or validate Flutter project without overwriting user work.
2. Run the default app on an available simulator/device.
3. Add app theme, basic navigation, and placeholder screens only.
4. Add linting and a minimal test.

Acceptance: app runs on at least one available target; format/analyze/test results recorded.

## Stage 2 — Product shell and onboarding

Tasks:
1. Build design tokens, typography, buttons, cards, progress components.
2. Build onboarding and learner preferences.
3. Build home/course-path navigation with mock data.
4. Add accessibility and responsive layout checks.

Acceptance: onboarding-to-home flow works with local/mock data.

## Stage 3 — Content model and first lesson player

Tasks:
1. Validate lesson JSON schema and content model.
2. Build a local/mock A1 lesson and lesson player.
3. Build vocabulary, grammar, quiz and answer feedback components.
4. Build audio playback controls against sample approved audio.

Acceptance: one complete lesson can be completed without a production backend.

## Stage 4 — Listening and pronunciation toolkit

Tasks:
1. Add listen-for-meaning and detail questions.
2. Add dictation/gap-fill.
3. Add minimal pairs and target sound activities.
4. Add tongue twister and shadowing user flows.
5. Add recording only after permission/consent and privacy behavior are defined.

Acceptance: all activities work with sample media and clear learner feedback.

## Stage 5 — Backend and accounts

Tasks:
1. Confirm Supabase project structure and region.
2. Design and review migrations.
3. Implement authentication and profile.
4. Add RLS policies and test authorization.
5. Load approved curriculum data and audio metadata.

Acceptance: authenticated users can access only permitted data; no privileged secret is present in the app.

## Stage 6 — AI Tutor prototype

Tasks:
1. Verify current Gemini Live API docs, supported models, regions, quotas, prices, and secure session approach.
2. Create a small backend-mediated proof of concept.
3. Add lesson-aware roleplay prompt and turn management.
4. Add transcript/feedback summary with minimal retention.
5. Add usage limits, error handling, and cost telemetry.

Acceptance: a small controlled voice session works; privacy and cost behavior are documented. Do not launch unlimited access.

## Stage 7 — Content generation and review pipeline

Tasks:
1. Define strict lesson and exercise JSON schemas.
2. Create prompts for English drafts and Bangladesh Bangla translations.
3. Add automated schema/duplicate checks.
4. Add human English/Bangla content review statuses.
5. Generate and review a first batch of A1 content and audio.

Acceptance: a reviewer can approve/reject/version lesson content; only approved content is visible to learners.

## Stage 8 — Weekly and monthly assessments

Tasks:
1. Implement the exam blueprint and category scoring.
2. Build weekly exam flow for all eight categories.
3. Build monthly cumulative blueprint across four weekly blocks.
4. Generate skill-wise reports and targeted revision recommendations.
5. Validate exam fairness and scoring confidence.

Acceptance: sample learners can complete exams and receive consistent, explainable reports.

## Stage 9 — XP, streaks, and leaderboard

Tasks:
1. Implement backend XP event ledger and idempotency.
2. Implement streak eligibility and recovery rules.
3. Add badge criteria.
4. Add weekly leaderboard and lifetime league tiers.
5. Add opt-in privacy and anti-farming checks.

Acceptance: users cannot award themselves XP from the client; weekly ranks reset while lifetime XP persists.

## Stage 10 — Pilot, hardening, and release readiness

Tasks:
1. Pilot with a small group of target learners and a teacher/reviewer.
2. Measure learning outcomes, completion, costs, and usability.
3. Fix content, audio, accessibility, and performance issues.
4. Prepare privacy policy, support process, and store metadata.
5. Verify current Google Play/App Store policies, fees, and release requirements.

Acceptance: release checklist, known limitations, support process, and API cost model approved.

## Task sizing rule

Prefer tasks that can be reviewed independently. Example: “Create the reusable lesson progress header and its widget test” is a good task. “Build the whole learning system” is too large.
