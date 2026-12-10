# Data Model Draft

Conceptual schema only. Do not create production migrations from this document without reviewing relationships, indexes, access policies, privacy, and expected query patterns.

## 1. Curriculum and content

### `levels`
- `id`, `code` (pre_a1/a1/a2/b1/b2/c1), `title`, `sort_order`, `published_at`

### `units`
- `id`, `level_id`, `title`, `description`, `sort_order`, `status`

### `lessons`
- `id`, `unit_id`, `title`, `objective`, `sort_order`, `estimated_minutes`, `status`, `version`

### `lesson_items`
- `id`, `lesson_id`, `type`, `skill`, `prompt_en`, `explanation_bn`, `content_json`, `answer_key_json`, `sort_order`, `status`, `version`

### `audio_assets`
- `id`, `lesson_item_id`, `storage_path`, `language`, `locale`, `voice_provider`, `voice_id`, `script_version`, `duration_ms`, `license`, `review_status`

### `content_reviews`
- `id`, `content_type`, `content_id`, `review_type`, `reviewer_id`, `status`, `notes`, `reviewed_at`

## 2. User learning data

### `profiles`
- `id` (auth user ID), `display_name`, `avatar_key`, `preferred_explanation_locale`, `current_level_id`, `leaderboard_opt_in`, `created_at`, `updated_at`

### `lesson_progress`
- `id`, `user_id`, `lesson_id`, `status`, `attempt_count`, `best_result`, `completed_at`, `updated_at`

### `exercise_attempts`
- `id`, `user_id`, `lesson_item_id`, `response_json`, `score`, `feedback_json`, `created_at`
- Keep only the minimum useful response/feedback data. Do not retain raw speech audio by default.

### `learner_error_tags`
- `id`, `user_id`, `skill_tag`, `error_type`, `evidence_count`, `last_seen_at`, `review_state`

### `review_queue`
- `id`, `user_id`, `lesson_item_id`, `due_at`, `interval_state`, `last_result`, `updated_at`

## 3. Assessment

### `assessment_blueprints`
- `id`, `type` (weekly/monthly), `level_id`, `version`, `blueprint_json`, `status`

### `assessment_attempts`
- `id`, `user_id`, `blueprint_id`, `started_at`, `submitted_at`, `total_score`, `status`

### `assessment_category_results`
- `id`, `attempt_id`, `category`, `score`, `max_score`, `confidence`, `feedback_json`

## 4. Gamification

### `xp_events`
- `id`, `user_id`, `event_key` (unique/idempotent), `activity_type`, `xp_delta`, `created_at`, `metadata_json`

### `streaks`
- `user_id`, `current_streak`, `longest_streak`, `last_eligible_activity_date`, `updated_at`

### `badges`
- `id`, `code`, `name`, `description`, `criteria_json`

### `user_badges`
- `user_id`, `badge_id`, `earned_at`

### `leaderboard_periods`
- `id`, `period_type`, `starts_at`, `ends_at`, `scope`, `status`

### `leaderboard_entries`
- `id`, `period_id`, `user_id`, `eligible_xp`, `rank_snapshot`, `updated_at`

## 5. Security notes

- Enable RLS on every user-owned table.
- A user must not read or modify another user's private profile, attempts, transcripts, or learning records.
- XP awards should be written through trusted backend logic with unique event keys; the client must not set its own XP balance.
- Leaderboard queries must reveal only opted-in public fields.
- Admin content publishing must use a distinct privileged role.
- Keep raw audio out of database rows; if ever stored, define separate consent, storage policy, expiry, and deletion controls.
