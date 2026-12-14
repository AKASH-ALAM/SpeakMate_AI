# Content, Translation, and Audio Pipeline

## 1. Content strategy

Create an original course. Use AI to draft content at scale, but do not publish unreviewed output. Start with a complete A1 starter pack, pilot it with learners, then expand to A2 and higher levels.

Content sources may inform teaching principles, word definitions, and pronunciation checks, but do not copy proprietary courses, textbook exercises, videos, recordings, branded characters, or app screens. Use public content only when its exact license permits the intended commercial use and attribution requirements are satisfied.

## 2. Lesson generation workflow

1. Curriculum designer defines level, unit, lesson objective, prerequisite, vocabulary, grammar, and target skill.
2. Gemini generates a structured draft using a strict schema.
3. A second review pass checks level fit, natural English, ambiguity, answer keys, and repetition.
4. Bangla translation is generated as context-aware natural `bn-BD`.
5. Human reviewer checks the English, Bangla meaning, examples, cultural context, and learner suitability.
6. Audio scripts are extracted and normalized.
7. TTS or human recordings are generated.
8. Audio is listened to and reviewed for pronunciation, pacing, names, numbers, pauses, and clipping.
9. Lesson is approved, versioned, and published.
10. Learner analytics and teacher feedback inform later revisions.

## 3. Translation rules

- Translate meaning in context, not word by word.
- Use natural Bangladesh Bangla, not unnatural literal phrasing.
- Preserve register: formal, polite, informal, friendly, professional, etc.
- Explain idioms and phrasal verbs by meaning and context.
- Preserve distinctions in tense, aspect, modality, and politeness.
- Include a short usage note when a direct Bangla equivalent would mislead.
- Keep a glossary so recurring terms have consistent translations.
- Store English source, Bangla translation, optional transliteration, IPA/phonetic hint, and reviewer status separately.
- Machine translation is a draft, not an approval signal.

## 4. Content data fields

Each lesson or exercise should be able to store:
- Stable ID and version.
- Level, unit, lesson order, skill tags.
- Learning objective and prerequisite IDs.
- English prompt, Bangla explanation, answer key, accepted variants, hints.
- Vocabulary/grammar/pronunciation tags.
- Audio asset ID and transcript.
- Source and license details if third-party material is used.
- Authoring model/tool and generation date where useful.
- English reviewer, Bangla reviewer, audio reviewer, approval status and timestamps.
- Publication status: draft, in_review, approved, published, retired.

## 5. Audio types and provider responsibilities

### Static lesson audio
Use a TTS provider or human recordings for vocabulary, dialogues, listening passages, shadowing scripts, and tongue twisters. Generate once, review, version, cache, and reuse. Keep audio separate from lesson text so providers can be changed.

### Dynamic AI tutor audio
Use a real-time conversational model only for interactive tutor sessions. Check current API support, model availability, regional restrictions, pricing, session limits, and terms before integration. Do not assume an AI subscription plan includes developer API usage.

### Learner speech
Capture microphone audio only after permission and a clear explanation. Prefer transient processing. Retain raw audio only where necessary and with explicit consent, retention rules, and deletion controls.

## 6. Bangladesh Bangla voice

Do not assume that a Bengali-India (`bn-IN`) synthetic voice is equivalent to a natural Bangladesh (`bn-BD`) voice. Listen-test actual voices with target users. If no suitable, licensed, natural `bn-BD` synthetic voice is available, record important Bangla instruction audio with a Bangladesh-native speaker under a written commercial-use agreement.

## 7. Audio asset pipeline

Approved script → TTS/human recording → quality review → normalized audio file → storage/CDN → lesson asset reference → Flutter audio player.

The player should support play/pause, replay, phrase looping, and learner-friendly slower playback. Keep audio formats, sample rates, and loudness consistent. Store metadata such as language, locale, voice/provider, script version, duration, license, and review status.

### 7.1 Current development samples

The Day 1 listening clips in `assets/audio/en/a1/w1_d1/` are **internal macOS `say` TTS drafts** (Samantha and Reed, en-US) generated from the reviewed scripts on 2026-12-14. They exist only to verify playback controls and layout. Their `license` field in `assets/lessons/a1_w1_d1.json` is marked as a replace-before-release draft sample. Before any public release, replace each clip with a reviewed, properly licensed recording, update `durationMs` and `scriptVersion`, re-run the audio asset test, and have the owner sign off on the English accent and pacing.

## 8. Cost and caching controls

- Generate static lesson audio in batches, not on every learner request.
- Cache approved output and regenerate only when the script or voice version changes.
- Track text-to-speech characters, storage, bandwidth, and AI live session usage.
- Add per-user limits and transparent usage feedback for expensive live AI features.
- Verify current Google AI, Gemini API, Google Cloud TTS, and Speech-to-Text billing separately.
