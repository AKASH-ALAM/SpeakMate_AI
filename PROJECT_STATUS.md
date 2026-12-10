# Project Status

> Update this file after every completed task. Do not mark a task complete unless its verification was actually performed.

## Current state

- Project: SpeakMate (provisional working name approved 2026-12-11; Dart package: `speakmate_ai`)
- Stage: **Stage 2 in progress — Tasks 2.1 & 2.2 completed (Design System + 4-Step Onboarding & Learner Preferences)**
- Implementation status: Stage 1 foundation + Stage 2 Task 2.1 design system + Stage 2 Task 2.2 onboarding vertical slice complete (`LearnerPreferences`, lazy `SharedPreferencesAsync` + in-memory adapters, Riverpod 3 `LearnerPreferencesNotifier`, and responsive 4-step privacy-first `OnboardingScreen` implemented with `16/16` passing tests and `app-debug.apk` verified).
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
- [ ] Live `flutter run` smoke check on connected physical Android phone (awaiting phone connection via USB/Wireless Debugging).

## Verified environment summary (2026-12-11)

- **Disk Space**: `30 GiB` available out of `228 GiB` (`85%` used; owner removed `/Applications/Xcode.app` and restored `/Library/Developer/CommandLineTools`).
- **Flutter & Dart**: Flutter `3.41.7` (stable) / bundled Dart `3.11.5` at `/opt/homebrew/share/flutter`.
- **Java / Android Build Toolchain**: OpenJDK `17.0.15` LTS (`/Users/akash/Library/Java/JavaVirtualMachines/ms-17.0.15/Contents/Home`), Gradle `8.14`, NDK `28.2.13676358`, Android SDK `36.1.0`, and `platform-tools/adb` verified healthy (`flutter build apk --debug` succeeded in `7.4s`).
- **Device Testing Workflow (Option B)**: Daily live testing directly on the owner's physical Android phone via ADB (USB or Wireless Debugging). Android Studio and emulators are not used; `ios/` code remains maintained in the repo for future Xcode/CI builds.
- **Git**: Local repository initialized via `/opt/homebrew/bin/git init` (no commits yet).

## Current blockers / decisions needed

- Connect physical Android phone via USB (or Wireless Debugging) with Developer Options enabled to verify `SpeakMate` live on hardware.
- Confirm visual identity and first English audio accent before Stage 3.
- Verify current Gemini Live API access, pricing, quotas, and regional availability before Stage 6.
- Verify current TTS/STT voice and locale availability for the chosen providers.
- Confirm whether a human Bangla reviewer/voice artist is available for launch content.

## Next task — exactly one

**Stage 2, Task 2.3 — Declarative GoRouter Shell + Onboarding Redirect Guard & Mock 4-Week A1 Course Path Screen** — wire `GoRouter` (`StatefulShellRoute.indexedStack` + `/loading` & `/onboarding` redirect guard via `learnerPreferencesProvider`), implement `CoursePathOverview` & `MockLearningPathRepository` with all 28 A1 lesson days + 4 weekly exams + 1 monthly comprehensive exam (33 nodes), build `CoursePathScreen` with Preferences editor & Lesson/Exam preview sheet, and add Stage 2 Task 2.4 end-to-end flow and responsive/accessibility tests.

Ask before installing tools, changing system configuration, adding packages, enabling billing, or creating paid cloud resources.

## Task log

| Date | Task | Result | Verification |
|---|---|---|---|
| 2026-12-11 | Stage 0: Workspace activation & environment inspection | Completed — Project Pack copied non-destructively to workspace root; Flutter 3.41.7, Android SDK, and Xcode status audited | Verified via `rsync`, `ls -la`, `flutter --version`, `flutter doctor -v`, `flutter emulators`, `xcrun simctl` |
| 2026-12-11 | Stage 1: Minimal Flutter foundation, Git init & Android APK build | Completed — Material 3 theme, 4-tab `AppShell`, accessible `bn-BD` placeholder screens, strict lints, widget tests, and debug APK built | Verified: `dart format --output=none --set-exit-if-changed lib test` (0 changes), `flutter analyze` (`No issues found!`), `flutter test` (`3/3 passed`), `flutter build apk --debug` (`app-debug.apk` built) |
| 2026-12-11 | Environment cleanup & Option B physical Android workflow setup | Completed — Freed ~28.4 GiB (`645 MiB` → `29 GiB` free) with all C#/.NET Core/Rider & active Flutter files preserved; Option B recorded in `DECISIONS.md` | Verified: `df -h /Users/akash` (`29Gi` avail), `ls -ld` on Rider/.dotnet/.nuget/RiderProjects, `flutter test` (`3/3 passed`), `flutter build apk --debug` (`4.1s`, `app-debug.apk` built) |
| 2026-12-11 | Stage 2, Task 2.1: Dependencies, design tokens & core UI primitives | Completed — Added `flutter_riverpod ^3.3.2`, `go_router ^17.5.0`, `shared_preferences ^2.5.6`; built semantic theme tokens, `ProviderScope` root, and 5 accessible UI widgets; updated `DECISIONS.md` | Verified: `dart format --output=none --set-exit-if-changed lib test` (19 files, 0 changes), `flutter analyze` (`No issues found!`), `flutter test` (`8/8 passed`), `flutter build apk --debug` (`36.2s`, `app-debug.apk` built) |
| 2026-12-11 | Stage 2, Task 2.2: Onboarding & learner preferences slice | Completed — Implemented `LearnerPreferences` domain, lazy `SharedPreferencesAsync` + in-memory repository, Riverpod 3 `LearnerPreferencesNotifier`, and responsive 4-step privacy-first `OnboardingScreen` | Verified: `dart format --output=none --set-exit-if-changed lib test` (26 files, 0 changes), `flutter analyze` (`No issues found!`), `flutter test` (`16/16 passed`), `flutter build apk --debug` (`7.4s`, `app-debug.apk` built) |
