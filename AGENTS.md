# AGENTS.md

## Project

This repository contains the source code and documentation for `Myfit`, a Flutter-based Android/iOS app for:

- food tracking,
- estimated calories, protein, sugar and macros,
- photo-based food estimation,
- barcode-based food lookup,
- exercise/workout import,
- daily energy balance,
- safe educational supplement guidance,
- AI-assisted coaching.

The main product document is:

- `docs/product/fitness_product_plan.md`

Read that document before making architecture or implementation decisions.

## Language and communication

- Communicate with the user in Spanish unless asked otherwise.
- Be direct and practical.
- Explain important decisions without overcomplicating them.
- If something depends on platform policy, API limits, health/privacy risk, or missing setup, say so clearly.

## Keyword workflow

If the user writes the keyword `AMARILLO` in uppercase, treat it as an instruction to create or refresh a continuity package before the session ends or the user changes environment.

That continuity package must include, at minimum:

- updated project state in `docs/handoff/current_status.md`,
- updated root-level `PROJECT_STATUS.md` with the exact resume point, verification and blockers,
- setup or resume notes for the current target OS in `docs/setup/`,
- any new agent instructions needed in `AGENTS.md` or `.agent/`,
- any useful resume prompt updates in `prompts/codex_start_prompt.md`,
- commit and push to GitHub if Git is available and the repo is configured.

Refresh every active Markdown document affected by the session. Do not rewrite archived context packs solely for continuity.

Do not wait for the user to restate the workflow once `AMARILLO` appears.

If the user writes the keyword `EMU` in uppercase, treat it as an Android emulator and Mac mini handoff instruction:

- Start the Android AVD with `flutter emulators --launch Pixel_10_Pro` from `mobile/fitness_app` and wait until `flutter devices` reports `emulator-5554` online.
- The current Mac mini SSH destination is `Mariano@192.168.1.244`. Its local name is `Marianos-Mini`. The Git repository is `/Volumes/HDD/Github/Myfit`; `/Users/macmini/Projects/Myfit` is a source mirror.
- The configured SSH identity is `~/.ssh/id_ed25519_macmini`; both Mac mini synchronization scripts use it by default. Override it only through `MYFIT_MACMINI_SSH_KEY` when needed.
- Run `scripts/git/sync_to_macmini.sh Mariano@192.168.1.244 /Volumes/HDD/Github/Myfit` when a committed Git synchronization is required. The script refuses a dirty worktree and never creates commits automatically.
- Start `scripts/git/watch_sync_to_macmini.sh Mariano@192.168.1.244 /Users/macmini/Projects/Myfit` in the background. It mirrors source changes to the Mac mini every 3 seconds without syncing secrets or generated artifacts.
- Provide the Mac mini command `open -a Simulator` to open the iOS Simulator, followed by `flutter run -d ios --dart-define-from-file=dart_defines.local.json` from `/Volumes/HDD/Github/Myfit/mobile/fitness_app` to launch Myfit. See `docs/setup/macos_resume.md` for the headless alternative if Simulator is unavailable.

## Current repository state

- Flutter project exists at `mobile/fitness_app`.
- Current main flow is guest-first: `welcome/splash`, `onboarding`, `dashboard`, `manual food entry`, `daily summary`, and `daily weight`.
- App state uses `Riverpod` with guest profile persisted locally via `shared_preferences`.
- Supabase project is connected and initial migrations were already applied remotely.
- Shared catalog and meal-photo AI backends exist via `backend/supabase/functions/food-catalog-upsert` and `backend/supabase/functions/meal-photo-analyze`.
- Workout demonstrations use `backend/supabase/functions/exercise-demo`, with AscendAPI credentials held in Supabase. Flutter and the Chrome routine builder share the routine shape; previews do not rewrite workouts.
- The Chrome extension is branded Killogram. Build its upload ZIP with
  `scripts/chrome/build_extension.py`; do not commit its generated
  `connection.json` or reintroduce server settings in the sign-in flow.
- Weekly-routine completion markers are stored locally per routine and calendar date, separate from the synced template and active workout set completion.
- Latest known local checks passed in CachyOS: `flutter analyze`, `flutter test`.

## Product priorities

Build in this order:

1. Supabase backend integration.
2. Auth and onboarding persistence.
3. Manual food tracking.
4. Nutrition database lookup.
5. Barcode scan.
6. Food photo upload and AI estimation.
7. Daily dashboard.
8. Health Connect on Android.
9. HealthKit on iOS.
10. Manual gym workout tracking.
11. Work/NEAT energy estimation.
12. Coach summary.
13. Safe supplement guidance.
14. Beta release preparation.

Do not start with complex AI agents before the base app works.

## Technical stack

- Flutter + Dart.
- Riverpod for state management.
- go_router for navigation.
- Supabase for Auth, PostgreSQL, Storage and Edge Functions.
- PostgreSQL with Row Level Security.
- Health Connect for Android.
- HealthKit for iOS.
- Open Food Facts and USDA FoodData Central for nutrition lookup.
- AI models only through backend functions, not directly from the mobile app.

Do not put API keys in Flutter client code.

## Architecture rules

Use feature-first structure:

```text
lib/
  app/
  core/
  features/
    auth/
    onboarding/
    dashboard/
    food/
    workout/
    coach/
    settings/
  shared/
```

Follow these rules:

- Keep UI separate from business logic.
- Use typed DTOs and immutable models when adding persistence.
- Add tests for calculations and core flows.
- Keep platform-specific code isolated.
- Prefer simple maintainable code over abstractions that are not needed yet.

## AI rules

- Food image estimation must always show a confidence score.
- The user must confirm food and portion before saving.
- AI must return structured JSON.
- Do not rely only on an LLM for nutrition facts if a reliable food database can be queried.
- Never give medical diagnosis.
- Supplement advice must be educational, conservative and safety-aware.
- If data comes from Strava, do not use it for AI/ML processing unless current Strava policy explicitly allows it.

## Health and privacy rules

- Ask only for necessary permissions.
- Explain why each permission is needed.
- Allow disconnecting health data sources.
- Allow data deletion and export.
- Do not sell health data.
- Do not use health data for ads.
- Avoid storing GPS routes in MVP.
- Use Row Level Security in Supabase.
- Store secrets only in backend environment variables.

## Development workflow

Before implementing a significant feature:

1. Read `docs/product/fitness_product_plan.md`.
2. Create or update an ExecPlan in `.agent/plans/`.
3. Explain the approach briefly.
4. Implement in small steps.
5. Add or update tests.
6. Run formatting, analysis and tests.
7. Summarize changed files and next steps.

Use these commands when available:

```bash
flutter pub get
dart format .
flutter analyze
flutter test
```

For backend or Supabase changes, document manual setup steps.

## Git rules

- Make small commits.
- Use meaningful commit messages.
- Do not commit secrets, `.env`, API keys or private tokens.
- Keep generated files out of Git unless they are required by Flutter platforms.
- Update documentation whenever behavior changes.

## First active implementation target

The next milestone is:

> Complete real-device QA and release/privacy closure for the existing guest-first plus Supabase OTP flow and hybrid remote persistence. Then consolidate guest-to-account migration and remote rehydration before Health Connect/HealthKit.
