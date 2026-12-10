# Technical Architecture — Proposal

This document is a starting proposal, not a mandate to install every package immediately. Validate current official documentation and build a minimal vertical slice before committing to detailed architecture.

## 1. Proposed stack

| Layer | Proposed technology | Notes |
|---|---|---|
| Mobile app | Flutter / Dart | Android and iOS |
| State management | Riverpod candidate | Validate team fit and current package health |
| Navigation | GoRouter candidate | Validate before adding dependency |
| Authentication | Supabase Auth candidate | Email and supported OAuth methods after review |
| Database | Supabase PostgreSQL | RLS required for user-owned records |
| Backend functions | Supabase Edge Functions or trusted server | Privileged API calls stay server-side |
| Static audio | TTS provider + object storage | Generate, review, cache and reuse |
| AI tutor | Gemini Live API candidate | Verify current API model, pricing, session and region support |
| Speech recognition | Provider abstraction | Evaluate Bengali/English locale support and task needs |
| Analytics | Privacy-conscious event layer | Avoid collecting unnecessary personal data |

## 2. Architectural boundaries

Keep separate modules for:
- Presentation: screens, widgets, navigation, accessibility.
- Application: state/controllers and use cases.
- Domain: entities, rules, scoring, lesson progression.
- Data: repositories, database DTOs, local cache.
- Services: audio playback, microphone, speech-to-text, TTS, AI tutor.

Suggested feature-first folders (adapt to actual project size):

```text
lib/
  app/
    app.dart
    router/
    theme/
  core/
    errors/
    network/
    audio/
    utils/
  features/
    onboarding/
    auth/
    profile/
    learning_path/
    lessons/
    listening/
    speaking/
    ai_tutor/
    assessment/
    progress/
    gamification/
    settings/
```

Do not create every folder or feature at the initial scaffold stage. Add folders as the relevant vertical slice is implemented.

## 3. High-level data flow

### Static lesson
Flutter app → authenticated content API/database → lesson metadata and approved audio URL → cached audio playback.

### AI tutor session
Flutter app → trusted backend verifies user and policy → server-side session/token setup according to current Gemini API design → real-time audio session → feedback summary → save minimal required transcript/feedback.

Never place a permanent privileged API key or Supabase service-role key in the client app. Confirm the current supported secure session/token pattern from the official API documentation during implementation.

### Lesson generation
Admin/content workflow → Gemini draft generation → validation and human review → approved lesson records → audio generation and review → publish to learner app.

## 4. Provider abstraction

Do not tie lesson data to one TTS or speech-recognition vendor. Define interfaces for:
- Audio playback/cache.
- TTS asset generation (admin/backend only).
- Speech recognition.
- Live AI conversation.
- Pronunciation feedback.

A provider switch should not require rewriting lesson content or UI.

## 5. Offline and network behavior

- Cache the current lesson's text and approved audio where license permits.
- Clearly identify which AI features require an internet connection.
- Let users finish non-AI exercises during temporary outages where possible.
- Retry transient requests carefully; do not duplicate XP or exam submissions.

## 6. Build strategy

Implement vertical slices: UI + model + repository + backend integration + tests for one feature, then proceed. Avoid designing a large abstract architecture before confirming real requirements.
