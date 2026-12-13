# Project Status

> Update this file after every completed task. Do not mark a task complete unless its verification was actually performed.

## Current state

- Project: SpeakMate (provisional working name approved 2026-12-11; Dart package: `speakmate_ai`)
- Stage: **Stage 3 in progress — Task 3.1 completed (Lesson Domain Schema, Validator & Reviewed A1 Day 1 Lesson Pack)**
- Implementation status: Stage 1 foundation + Stage 2 product shell & onboarding + Stage 3 Task 3.1 lesson schema & content slice complete (`LessonPack`, `LessonStep`, `VocabularyEntry`, `GrammarNote`, `AudioAssetRef`, `ContentReviewMetadata`, `LessonSchemaValidator`, `LocalAssetLessonRepository`, `InMemoryLessonRepository`, Riverpod `publishedLessonProvider`, and bundled 11-step `assets/lessons/a1_w1_d1.json` verified with `35/35` passing tests, `app-debug.apk`, and `build/web`).
- Platforms: Android and iOS
- Initial audience: Bangla-speaking English learners
- Preferred stack: Flutter/Dart + Riverpod + GoRouter + Supabase + Gemini; validate backend/AI details before Stages 5–6.

## Completed

- [x] Product concept and core feature direction collected.
- [x] Daily learning activities specified at product level.
- [x] Weekly and monthly assessment concept specified.
- [x] XP and leaderboard concept specified.
- [x] Content, Bangla translation QA, and audio pipeline proposed.
- [x] Existing repository inspected by Antigravity (Project Pack copied non-destructively to workspace root; original `SpeakMate_AI_Project_Pack/` preserved).
- [x] Flutter/Android/iOS development environment verified.
- [x] Local Git repository initialized (`/opt/homebrew/bin/git init`) and `.gitignore` hardened for secrets.
- [x] Flutter Android/iOS project scaffolded without overwriting Project Pack files; display name set to `SpeakMate`.
- [x] Stage 1 Material 3 theme, 4-tab navigation shell, accessible `bn-BD` placeholder screens, strict lints, and widget tests implemented.
- [x] Verified `dart format` (0 changes needed), `flutter analyze` (`No issues found!`), `flutter test` (`3/3 passed`, including `320x568` at `1.8x` text scale), and `flutter build apk --debug` (`app-debug.apk` built using OpenJDK `17.0.15` LTS).
- [x] Reclaimed ~28.4 GiB disk space (`645 MiB` → `29 GiB` free; later `30 GiB` after owner removed `Xcode.app`) by removing unused emulators (`Pixel_9`, `.Genymobile`), superseded 2025 Gradle wrappers/caches, old NDK 27, uninstalled 2024–2025 non-Rider JetBrains leftovers, duplicate 2025 JDKs, and Homebrew cache — preserving 100% of C#/.NET Core/Rider tools and active Flutter Android toolchain.
- [x] Stage 2, Task 2.1: Validated and added `flutter_riverpod` (`^3.3.2`), `go_router` (`^17.5.0`), and `shared_preferences` (`^2.5.6`); built SpeakMate semantic color/spacing/typography tokens (`SpeakMateSemanticColors`, `AppSpacing`, `AppTypography`) and reusable accessible UI primitives (`SmPrimaryButton`, `SmSecondaryButton`, `SmSelectionCard`, `SmLabeledProgressBar`, `SmStatusChip`) with `8/8` passing tests and `app-debug.apk` build verification.
- [x] Stage 2, Task 2.2: Built Onboarding & Learner Preferences vertical slice (`LearnerPreferences`, `LearnerPreferencesRepository`, lazy `SharedPreferencesAsync` + `InMemoryKeyValueStore` adapters, Riverpod 3 `LearnerPreferencesNotifier`, and responsive 4-step privacy-first `OnboardingScreen`) with `16/16` passing tests (including `320x568` at `1.8x` text scale and save-error recovery) and `app-debug.apk` verified.
- [x] Stage 2, Tasks 2.3 & 2.4: Wired declarative `GoRouter` (`StatefulShellRoute.indexedStack` + `/loading` startup/retry screen & `/onboarding` redirect guard via `appRouterProvider`), built the 33-node 4-week A1 Course Path vertical slice (`CoursePathOverview`, `MockLearningPathRepository`, 28 daily lessons + 4 weekly exams + 1 monthly comprehensive exam, `CoursePathScreen`, `PathNodeCard`, `PathNodePreviewSheet` with 100-mark 8-category blueprint, and live `LearnerPreferencesSheet`), and verified end-to-end flow, dark mode, semantics, touch targets, and `320x568` @ `1.8x` text-scale layouts with `25/25` passing tests and `app-debug.apk` (`38.4s`).
- [x] Local Web Preview Target: Scaffolded `web/` with SpeakMate metadata (`web/index.html`, `web/manifest.json`), verified `flutter build web` (`34.5s`), `flutter analyze` (`No issues found!`), and `flutter test` (`25/25 passed`), and launched local preview server on port `8080` for desktop Chrome and iPhone Safari testing over Wi-Fi.
- [x] Stage 3, Task 3.1: Built strict lesson domain models (`LessonPack`, `LessonStep`, `VocabularyEntry`, `GrammarNote`, `AudioAssetRef`, `ContentReviewMetadata`, `NonRecordingFallback`, `RoleplayScenario`), `LessonSchemaValidator` (curriculum load, prerequisites, hidden listening transcripts, non-recording fallbacks, and English/Bangla/audio publication gates), `LocalAssetLessonRepository` + `InMemoryLessonRepository` + Riverpod `publishedLessonProvider`, and authored original 11-step reviewed starter pack `assets/lessons/a1_w1_d1.json` (`Hello and Goodbye`) with `35/35` passing tests, `app-debug.apk` (`8.6s`), and `build/web` (`25.1s`).
- [ ] Live `flutter run` smoke check on connected physical Android phone (awaiting phone connection via USB/Wireless Debugging).

## Verified environment summary (2026-12-11)

- **Disk Space**: `30 GiB` available out of `228 GiB` (`85%` used; owner removed `/Applications/Xcode.app` and restored `/Library/Developer/CommandLineTools`).
- **Flutter & Dart**: Flutter `3.41.7` (stable) / bundled Dart `3.11.5` at `/opt/homebrew/share/flutter`.
- **Java / Android Build Toolchain**: OpenJDK `17.0.15` LTS (`/Users/akash/Library/Java/JavaVirtualMachines/ms-17.0.15/Contents/Home`), Gradle `8.14`, NDK `28.2.13676358`, Android SDK `36.1.0`, and `platform-tools/adb` verified healthy (`flutter build apk --debug` succeeded in `7.4s`).
- **Device Testing Workflow (Option B + Local Web Preview)**: Daily live native testing on physical Android phone via ADB (USB/Wi-Fi), plus local Flutter Web preview (`web/`) for rapid UI/flow testing in Mac Chrome (`http://localhost:8080` or `flutter run -d chrome`) and iPhone Safari over Wi-Fi (`http://<mac-lan-ip>:8080`). Android Studio, emulators, and local Xcode are not used; `ios/` code remains maintained in the repo for future Xcode/CI builds.
- **Git**: Local repository on `master` synced with `origin/master` (manual/owner-approved commits only).

## Current blockers / decisions needed

- Connect physical Android phone via USB (or Wireless Debugging) with Developer Options enabled to verify `SpeakMate` live on hardware.
- Confirm visual identity and first English audio accent before Stage 3.
- Verify current Gemini Live API access, pricing, quotas, and regional availability before Stage 6.
- Verify current TTS/STT voice and locale availability for the chosen providers.
- Confirm whether a human Bangla reviewer/voice artist is available for launch content.

## Next task — exactly one

**Stage 3, Task 3.2 — Daily Lesson Player Session State & Interactive Lesson Shell** — implement `LessonSessionNotifier` and `LessonPlayerScreen` (replacing the Stage 1 placeholder on the Lesson tab and wired from `CoursePathScreen` preview actions) to load `a1_w1_d1` via `publishedLessonProvider`, manage step-by-step progression across all 11 activities, display vocabulary/grammar reference sheets, track per-step completion/accuracy, and present a clear end-of-lesson summary without a production backend.

Ask before installing tools, changing system configuration, adding packages, enabling billing, or creating paid cloud resources.

## Task log

| Date | Task | Result | Verification |
|---|---|---|---|
| 2026-12-11 | Stage 0: Workspace activation & environment inspection | Completed — Project Pack copied non-destructively to workspace root; Flutter 3.41.7, Android SDK, and Xcode status audited | Verified via `rsync`, `ls -la`, `flutter --version`, `flutter doctor -v`, `flutter emulators`, `xcrun simctl` |
| 2026-12-11 | Stage 1: Minimal Flutter foundation, Git init & Android APK build | Completed — Material 3 theme, 4-tab `AppShell`, accessible `bn-BD` placeholder screens, strict lints, widget tests, and debug APK built | Verified: `dart format --output=none --set-exit-if-changed lib test` (0 changes), `flutter analyze` (`No issues found!`), `flutter test` (`3/3 passed`), `flutter build apk --debug` (`app-debug.apk` built) |
| 2026-12-11 | Environment cleanup & Option B physical Android workflow setup | Completed — Freed ~28.4 GiB (`645 MiB` → `29 GiB` free) with all C#/.NET Core/Rider & active Flutter files preserved; Option B recorded in `DECISIONS.md` | Verified: `df -h /Users/akash` (`29Gi` avail), `ls -ld` on Rider/.dotnet/.nuget/RiderProjects, `flutter test` (`3/3 passed`), `flutter build apk --debug` (`4.1s`, `app-debug.apk` built) |
| 2026-12-11 | Stage 2, Task 2.1: Dependencies, design tokens & core UI primitives | Completed — Added `flutter_riverpod ^3.3.2`, `go_router ^17.5.0`, `shared_preferences ^2.5.6`; built semantic theme tokens, `ProviderScope` root, and 5 accessible UI widgets; updated `DECISIONS.md` | Verified: `dart format --output=none --set-exit-if-changed lib test` (19 files, 0 changes), `flutter analyze` (`No issues found!`), `flutter test` (`8/8 passed`), `flutter build apk --debug` (`36.2s`, `app-debug.apk` built) |
| 2026-12-11 | Stage 2, Task 2.2: Onboarding & learner preferences slice | Completed — Implemented `LearnerPreferences` domain, lazy `SharedPreferencesAsync` + in-memory repository, Riverpod 3 `LearnerPreferencesNotifier`, and responsive 4-step privacy-first `OnboardingScreen` | Verified: `dart format --output=none --set-exit-if-changed lib test` (26 files, 0 changes), `flutter analyze` (`No issues found!`), `flutter test` (`16/16 passed`), `flutter build apk --debug` (`7.4s`, `app-debug.apk` built) |
| 2026-12-14 | Stage 2, Tasks 2.3 & 2.4: GoRouter shell, redirect guard, 33-node A1 Course Path & a11y/responsive checks | Completed — Wired declarative `GoRouter` (`StatefulShellRoute.indexedStack` + `/loading` & `/onboarding` redirect guard), built 33-node mock A1 `CoursePathScreen` (28 lessons + 4 weekly exams + 1 monthly exam), `PathNodePreviewSheet` (100-mark 8-category blueprint), `LearnerPreferencesSheet`, and added end-to-end/responsive/a11y tests | Verified: `dart format --output=none --set-exit-if-changed lib test` (36 files, 0 changes), `flutter analyze` (`No issues found!`), `flutter test` (`25/25 passed`), `flutter build apk --debug` (`38.4s`, `app-debug.apk` built) |
| 2026-12-14 | Local Flutter Web preview setup (Chrome & iPhone Safari LAN) | Completed — Scaffolded `web/` target with SpeakMate branding, verified `build/web`, updated `DECISIONS.md`, and started background preview server on port `8080` | Verified: `flutter build web` (`34.5s`, `build/web` built), `flutter analyze` (`No issues found!`), `flutter test` (`25/25 passed`), `curl -I` HTTP `200 OK` on localhost and LAN IP |
| 2026-12-14 | Stage 3, Task 3.1: Lesson domain schema, validator & reviewed A1 Day 1 pack | Completed — Built `lesson_models.dart`, `lesson_schema_validator.dart`, `LocalAssetLessonRepository`/`InMemoryLessonRepository`, `publishedLessonProvider`, registered `assets/lessons/`, authored 11-step `a1_w1_d1.json` (`Hello and Goodbye`), and added 10 schema/pack/gate unit tests | Verified: `dart format --output=none --set-exit-if-changed lib test` (42 files, 0 changes), `flutter analyze` (`No issues found!`), `flutter test` (`35/35 passed`), `flutter build apk --debug` (`8.6s`), `flutter build web` (`25.1s`) |
