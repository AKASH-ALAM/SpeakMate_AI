# Product Requirements — SpeakMate AI

## 1. Product summary

SpeakMate AI is a mobile English-learning app that combines a structured, progressive course with an AI speaking tutor. It should help learners understand spoken English, pronounce clearly, respond naturally, and communicate in everyday situations. It is not merely a chatbot and not a clone of an existing language app.

## 2. Initial audience and localization

- Primary initial audience: Bangla-speaking beginner and lower-intermediate learners.
- Main explanation language: natural Bangladesh Bangla (`bn-BD`) for early levels.
- Learning language: English.
- Initial platforms: Android and iOS.
- Future direction: allow additional interface languages and learner regions without redesigning the curriculum engine.

## 3. Product principles

1. Learning outcomes before gamification.
2. Listening and speaking are practiced every study day.
3. Learners move from supported practice to independent speaking.
4. Feedback is specific, kind, and actionable.
5. Review returns at spaced intervals and adapts to learner errors.
6. AI-generated content is reviewed before publication.
7. XP and ranks motivate practice but never represent actual English proficiency.
8. Protect learner privacy, especially voice data and minors' data.
9. Use original curriculum, wording, illustrations, audio, and interaction design.

## 4. Core learner journey

1. Onboarding and learning-goal selection.
2. Optional placement/diagnostic activity; do not assign a formal CEFR level from an unvalidated test.
3. Select or receive a suitable starting level.
4. Follow a visible course path with units and lessons.
5. Complete a daily lesson with listening, pronunciation, speaking, vocabulary, grammar, reading, and writing practice.
6. Review weak items through spaced repetition.
7. Complete a weekly exam after each 7-day learning block.
8. Complete a monthly comprehensive exam after four blocks.
9. Receive a skill-wise report and personalized revision plan.
10. Earn XP, streaks, badges, and leaderboard rank for eligible learning activity.

## 5. Main features

### Learning path

- CEFR-inspired levels: Pre-A1, A1, A2, B1, B2, C1.
- Levels contain units; units contain lessons and review activities.
- Lessons have prerequisites and measurable learning objectives.
- Learners can revisit completed lessons.
- Unlocking should depend on learning progress and mastery rules, not spending or XP alone.

### Daily lesson

Use `DAILY_LESSON_SPEC.md` as the detailed specification. Target duration is about 25 minutes, adjustable to learner level and accessibility needs.

### AI Tutor

- Real-time voice conversation where supported and affordable.
- Beginner-friendly language and adjustable speaking speed.
- Roleplay linked to the current lesson topic.
- One question or correction at a time; avoid overwhelming the learner.
- Bangla explanation can be requested at early levels.
- Gentle recasts and targeted correction, not constant interruption.
- End-of-session summary: useful expressions, recurring mistakes, and one next practice goal.
- Do not claim a precise accent score unless a validated assessment method supports it.

### Progress and revision

- Daily completion and streak history.
- Skill-wise progress for listening, speaking, pronunciation, fluency, vocabulary, grammar, reading, and writing.
- Error history and spaced review queue.
- Weekly and monthly assessment history.

### Gamification

- XP from meaningful, eligible practice.
- Weekly leaderboard and optional friends/global/country views.
- League tiers and badges.
- Anti-repetition farming controls.
- User can control display name and avatar; participation in public leaderboards should be opt-in.

## 6. MVP boundary

Build a narrow, complete learning experience before adding every advanced feature.

### MVP must include

- Flutter app shell and navigation.
- Onboarding and learner profile.
- A1 learning path with an initial reviewed content pack.
- Daily lesson player with cached audio and repeat/slow playback.
- Vocabulary, grammar, listening, dictation, shadowing, tongue twister, and speaking activities.
- Basic AI roleplay prototype with clear usage limits.
- Weekly exam and one monthly cumulative exam flow.
- Skill-wise feedback and revision recommendations.
- XP, streak, and a simple weekly leaderboard (can be feature-flagged until backend safeguards are ready).
- Privacy settings and clear microphone/audio consent.

### Defer until after MVP validation

- Full C1 course.
- Large public social network or chat.
- Competitive tournaments with prizes.
- Subscription billing and ad monetization.
- Multiple AI providers and complex model routing.
- Full automatic pronunciation scoring without validation.
- Offline downloads of the entire course.

## 7. Success measures

Track product learning indicators, not just screen views:
- Daily lesson completion rate.
- Weekly exam completion rate.
- Improvement by skill across repeated assessments.
- Return rate after 7 and 28 days.
- Speaking activity completion and learner opt-in.
- Number of recurring errors reduced after targeted practice.
- AI session cost per active learner and per completed learning goal.
- Crash-free sessions and audio playback success.

Do not optimize XP, streaks, or time-in-app at the expense of learning quality or learner wellbeing.
