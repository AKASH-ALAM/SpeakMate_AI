# Product and Technical Decisions

This file records decisions so the agent does not silently reinterpret them. Use `Proposed`, `Approved`, or `Needs validation` for each entry.

## Approved product direction

| Topic | Decision | Status |
|---|---|---|
| App concept | Original structured English-learning app with an integrated AI Tutor | Approved |
| Initial audience | Bangla-speaking learners improving practical English | Approved |
| Platforms | Android and iOS | Approved |
| Client technology | Flutter/Dart | Approved |
| IDE | Google Antigravity | Approved |
| AI direction | Gemini for AI-assisted content and conversational tutor | Approved in principle; API details need validation |
| Backend direction | Supabase | Proposed; confirm architecture and current pricing before production |
| Course approach | CEFR-inspired Pre-A1, A1, A2, B1, B2, C1 progression | Approved as a curriculum design target; not a certification claim |
| Daily practice | Listening, shadowing, tongue twister, pronunciation, vocabulary, grammar, reading, writing and AI roleplay | Approved |
| Assessment | Weekly assessment after each 7-day learning block; comprehensive monthly assessment covering all four blocks | Approved concept; calendar scheduling to be implemented carefully |
| Gamification | XP, streaks, badges, leagues and leaderboard | Approved concept; XP is separate from proficiency score |
| Content | Original AI-assisted content with human review | Approved |
| Bangla | Natural Bangladesh Bangla (`bn-BD`) | Approved |
| Local version control | Local Git repository initialized (`git init`); manual/approved commits only | Approved (2026-12-11) |
| Local device testing | Option B: Test daily directly on physical Android phone via ADB (USB/Wi-Fi) without Android Studio, emulators, or local Xcode; keep `ios/` code maintained for later Xcode/CI testing | Approved (2026-12-11) |
| Local web preview | Flutter `web/` target scaffolded for local UI/flow preview in desktop Chrome (`http://localhost:8080` / `flutter run -d chrome`) and iPhone Safari over LAN (`http://<mac-lan-ip>:8080`); Android and iOS remain the primary production platforms | Approved (2026-12-14) |
| Lesson audio playback | `just_audio: ^0.10.6` (MIT; Android/iOS/web; Flutter >=3.27.0) hidden behind an injectable `LessonAudioService`/factory provider so the provider can change; `audioplayers 6.8.1` was rejected because it requires Flutter >=3.44.0 while this project uses Flutter 3.41.7 | Approved (2026-12-14) |
| Development sample audio | 13 short en-US macOS `say` TTS clips generated from the reviewed Day 1 scripts under `assets/audio/en/a1/w1_d1/`, tagged `Internal macOS TTS sample — draft for controls verification, replace before release`; used only to exercise playback controls | Approved as temporary development samples (2026-12-14) |
| Listening comprehension flow | Listening-choice steps keep the existing main-idea single-choice prompt and may add optional `detailQuestions`; learners answer the main idea then each detail question in order before the transcript is revealed; a miss on any question flags the step for review and `attemptsCount` aggregates all checks | Approved (2026-12-15) |
| Dictation / gap-fill flow | Listening text-input steps may add optional sequential `dictationItems` (`kind: "dictation"` or `"gap_fill"`, with gap-fill prompts containing exactly one `____` blank) instead of a single `canonicalAnswer`; learners complete each item in order with `Next Item`, the transcript stays hidden until the final item, punctuation/case/apostrophe differences and approved `acceptedVariants` are ignored, and any miss flags the step for review with `attemptsCount` aggregating all checks; `detailQuestions` and `dictationItems` cannot be mixed on one step | Approved (2026-12-15) |
| Pronunciation lab flow | `pronunciation_lab` single-choice steps may add optional sequential `pronunciationItems` (`target_sound` or `minimal_pair`) in place of step-level options; items require audio and a transcript hidden until the final check, minimal-pair items require exactly two word options plus bilingual meaning differences, feedback emphasizes intelligibility and sound contrast rather than accent elimination, and legacy single-question pronunciation labs stay supported | Approved (2026-12-15) |
| Guided speaking flows | Tongue twister and shadowing speaking steps may add optional sequential `speakingStages` (`slow_and_clear` → `natural_speed` for tongue twisters; `listen` → `chunk_practice` → `shadow_along` for shadowing) with per-stage/per-chunk self-check confirmations, clarity/focus cues, and `Next Round`/`Next Chunk`/`Next Stage` progression before the final speaking check; chunk practice steps through `practiceChunks` one at a time, no audio is recorded, non-recording fallbacks bypass the stages, and legacy speaking steps without stages stay supported | Approved (2026-12-15) |
| Consent-gated voice recording | Optional local voice recording is implemented behind `VoiceRecordingService`/`PlatformVoiceRecordingService` (`MethodChannel('speakmate_ai/recording')` with native Android `MediaRecorder` and iOS `AVAudioRecorder`, without third-party recorder packages); `recordVoiceConsent` is off by default, microphone permission is requested only when the learner taps `Start Recording`, at most one temporary clip (max 20s) is stored in the platform cache directory for immediate local playback and deleted on stage/step change, tab switch, app backgrounding, disposal, consent withdrawal, or manual `Delete`, and non-recording self-check remains first-class | Approved (2026-12-15) |

## Important scheduling clarification

The learner should complete **7 lesson days**, then take a **weekly exam**. Repeat this for four learning weeks. After the fourth weekly block, take a **monthly comprehensive exam** covering all four blocks. This is a 4-week learning cycle with assessment days, not necessarily a fixed 28-calendar-day month. Do not remove a lesson day to force the exam into Day 7. The product owner can later choose a calendar-month schedule if desired.

## Proposed / needs validation

| Topic | Current proposal | Status |
|---|---|---|
| Working name | SpeakMate (Dart package: `speakmate_ai`) | Approved as provisional working name by owner (2026-12-11) |
| State management | Riverpod (`flutter_riverpod: ^3.3.2`, manual `Notifier`/`AsyncNotifier` without codegen) | Approved (2026-12-11) |
| Navigation | GoRouter (`go_router: ^17.5.0`, `StatefulShellRoute.indexedStack`) | Approved (2026-12-11) |
| Local preferences storage | `shared_preferences: ^2.5.6` (`SharedPreferencesAsync` behind repository abstraction) | Approved for local onboarding/device settings (2026-12-11) |
| Static lesson audio | Generate with a suitable TTS provider, review, cache and store; replace the current draft macOS TTS samples with licensed final recordings before release | Needs validation |
| English voice accent | Start with one clear, consistent accent; choose after listening tests; the current Samantha/Reed en-US clips are placeholders only | Needs owner decision |
| Bangla audio | Use reviewed Bangladesh-native recordings if no natural `bn-BD` TTS is suitable | Needs validation |
| Voice storage | Do not retain raw learner audio by default | Approved privacy principle |
| Monetization | Defer until core learning experience and API costs are measured | Proposed |

## Change protocol

Before changing an approved decision, explain the reason, user impact, cost/security implications, and alternatives. Ask the owner to approve the change. Record the decision and date here.
