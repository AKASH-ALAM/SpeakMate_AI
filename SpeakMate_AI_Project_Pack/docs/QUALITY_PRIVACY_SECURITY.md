# Quality, Privacy, Security, and Accessibility

## 1. Engineering quality gates

For each task:
- Run `dart format` on changed Dart files.
- Run `flutter analyze`.
- Run relevant unit/widget/integration tests.
- Test loading, empty, error, offline, and permission-denied states where relevant.
- Report any test not run and why.

Add tests for:
- Lesson progression and prerequisites.
- Exam blueprint coverage and scoring.
- XP event idempotency and anti-farming rules.
- Translation/content schema validation.
- Audio playback and retry behavior.
- RLS policies and authorization boundaries.
- AI service failure and usage-limit handling.

## 2. Privacy requirements

- Request microphone permission only when the learner starts a voice activity.
- Explain why audio is needed before recording or streaming.
- Prefer transient audio processing and minimal transcript/feedback storage.
- Do not store raw learner audio by default.
- Provide clear controls for account/data deletion and consent withdrawal.
- Define retention periods before collecting recordings or detailed transcripts.
- Make leaderboard participation opt-in and support private display names.
- Prepare a privacy policy before public beta and verify store requirements.

## 3. Security requirements

- Never commit API keys, service-role keys, signing keys, or passwords.
- Keep production secrets in a trusted backend secret store.
- Enable and test RLS for user-owned tables.
- Validate all backend inputs and enforce server-side authorization.
- Rate-limit live AI sessions and expensive operations.
- Prevent duplicate assessment submissions and XP replay.
- Avoid leaking personal data in analytics, crash reports, or logs.
- Review dependencies for maintenance, license, security advisories, and platform compatibility.

## 4. AI safety and reliability

- Treat AI-generated lessons and translations as untrusted drafts until reviewed.
- Do not let AI invent exam answer keys or change approved curriculum silently.
- Provide uncertainty language when speech assessment confidence is low.
- Do not shame learners or label accents as bad; focus on intelligibility and specific sounds.
- Use age-appropriate content; define additional safeguards if children/minors are allowed.
- Do not use private learner transcripts to train or fine-tune systems without clear consent and lawful basis.

## 5. Accessibility

- Support text scaling and screen readers.
- Do not rely on color alone for scores or status.
- Provide captions/transcripts for listening content after the listening attempt.
- Offer alternatives for users who cannot or do not wish to record speech.
- Ensure buttons, audio controls, and timers are accessible.
