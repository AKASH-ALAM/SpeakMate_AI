# Assessment and Gamification Specification

## 1. Assessment calendar

The learner completes **seven lesson days**, then takes a weekly exam. Repeat for four learning weeks. After the fourth block, take a monthly comprehensive exam covering all four blocks.

This is a four-week learning cycle with separate assessment days; it is not forced into exactly 28 calendar days. The app should show a clear calendar and reminders. Do not silently replace one of the seven learning days with an exam.

## 2. Weekly exam

Suggested total: 100 marks.

| Category | Marks | Example task types |
|---|---:|---|
| Listening | 20 | Gist, detail, dictation, speaker intent |
| Speaking | 15 | Guided response, self-introduction, topic response |
| Pronunciation & Shadowing | 15 | Target sounds, phrase imitation, intelligibility |
| Fluency & Conversation | 10 | Spontaneous responses, turn-taking, pause management |
| Vocabulary | 10 | Meaning in context, collocations, sentence use |
| Grammar | 10 | Correct form, error correction, sentence creation |
| Reading | 10 | Comprehension and inference appropriate to level |
| Writing | 10 | Short message, sentences, paragraph appropriate to level |

The exam must cover all objectives taught in that seven-day block. Use new examples where possible.

## 3. Monthly comprehensive exam

- Covers the four completed weekly blocks.
- Includes all eight categories.
- Suggested duration: 40–50 minutes, with speaking tasks split into manageable segments.
- Use a balanced blueprint across the four weeks and all skills.
- Include both familiar structures and transfer tasks with new examples.
- Avoid testing content that has not been taught or made available for practice.
- The monthly exam may use a separate score report from the final weekly exam.

## 4. Scoring and proficiency reporting

- Report total score and each category score.
- Report confidence/coverage where automatic assessment is uncertain.
- Do not present AI speech estimates as an official CEFR result.
- Do not let XP determine exam marks, skill mastery, placement, or course progression.
- Mastery decisions should consider multiple attempts and performance over time.

Initial feedback bands (tune after pilot testing):
- 85–100: Strong performance
- 70–84: Good progress
- 50–69: More practice recommended
- 0–49: Focused revision recommended

These are product feedback labels, not validated language proficiency bands.

## 5. Post-exam feedback

For each category provide:
- What the learner did well.
- The specific error or gap.
- One short example of a better answer.
- A recommended exercise.
- A link to the relevant lesson or review item.

Do not overload learners with a long list of corrections. Prioritize one to three high-impact targets.

## 6. XP proposal

Initial tunable rewards:

| Activity | XP |
|---|---:|
| Daily lesson completion | 25 |
| Shadowing completion | 5 |
| Tongue twister completion | 5 |
| Listening drill completion | 5 |
| AI speaking practice completion | 10 |
| Daily revision completion | 5 |
| Weekly exam completion | Up to 50 |
| Monthly exam completion | Up to 100 |
| Seven-day streak bonus | 20 |

Rules:
- Award points for eligible completion and quality thresholds, not repeated taps.
- Apply daily caps or idempotent event IDs to prevent XP farming.
- Do not award more XP for using paid AI features than for equivalent learning activity.
- Keep the XP ledger auditable; avoid directly editing a user's total balance.
- XP values are initial tuning values and must be tested with learner behavior and cost.

## 7. Ranking and leagues

- Lifetime XP determines a learner's long-term league tier.
- Weekly earned XP determines weekly leaderboard rank and resets for the next competition period.
- Monthly champion can be based on monthly eligible XP, with an explicit tie-break rule.
- Optional leaderboards: friends, global, and country/region. Public participation should be opt-in.
- Avoid exposing a learner's real name, location, voice, or progress without permission.
- Proposed tiers (tune later): Bronze, Silver, Gold, Platinum, Diamond.
- Do not compare XP rank with actual English proficiency.

## 8. Anti-abuse and fairness

- Make reward events idempotent on the backend.
- Detect duplicate/replayed completions.
- Do not reward unlimited replay of the same simple item.
- Provide fair access for learners with slower devices, disabilities, or limited connectivity.
- Avoid punitive streak-loss mechanics; offer a pause or recovery option.
