# Myfit Routine Builder for Chrome

The extension lets an authenticated Myfit user build weekly gym routines from a desktop browser. It syncs its routine library with the Flutter app through Supabase.

## Prerequisites

- The migration `backend/supabase/migrations/20261117_000004_workout_routines.sql` has been applied to the linked Supabase project.
- Email OTP is enabled in Supabase Auth.
- The Flutter app is run with `SUPABASE_URL` and `SUPABASE_ANON_KEY` configured.

## Load locally in Chrome

1. Open `chrome://extensions`.
2. Enable **Developer mode**.
3. Select **Load unpacked**.
4. Select `extensions/myfit-routine-builder` from this repository.
5. Pin **Myfit Routine Builder** from Chrome's extensions menu.

## Connect and sign in

1. Open the extension and choose **Open connection settings**.
2. Enter the same `SUPABASE_URL` and `SUPABASE_ANON_KEY` used by Flutter. The anonymous key is safe for a client application; never use a `service_role` key.
3. Enter the same email used in Myfit and request a code.
4. Paste the email OTP in the extension. Pasting is intentionally allowed for accessibility and password-manager support.
5. Create/edit routines and select **Push Routine to Mobile** (`Ctrl+S` or `⌘S`). **Cloud saved** means Supabase accepted the save; in the mobile app, use **Reload routines** to fetch it.

After updating the source, reload the unpacked extension from `chrome://extensions`
and reopen any editor tab. The current version is `0.2.5`. It renews a valid
saved session automatically or shows OTP sign-in again when renewal fails.

## Synchronization behavior

- The browser stores one `WorkoutRoutineLibrary` document per authenticated user in `public.workout_routines`.
- Flutter reads that document after authentication and writes each later routine edit to it.
- In Flutter, open **Manual workout** → **Edit weekly routine** → **Reload routines** to force a manual download after a browser save.
- The local Flutter data remains an offline cache.
- Simultaneous browser and phone edits use last-write-wins. Avoid editing the same routine in both places at once.

## Security and privacy

- The extension requests only Chrome's local storage permission and access to the configured Supabase project endpoint.
- It does not read web pages, browser history or browsing activity.
- The user's short-lived Supabase session is stored in Chrome extension storage.
- Row Level Security restricts every routine document to its authenticated owner.

## Exercise demonstrations (0.2.1)

In the Chrome editor, use **View exercise** below an exercise. In Flutter, the
same action is on the weekly routine cards and inside expanded exercises in
Workout. The preview loads only on demand and requires a signed-in Myfit
session. The app shows the provider thumbnail and lets you play its MP4.

- Configure `RAPIDAPI_KEY` as a Supabase Edge Function secret on the same
  project used by both clients. Deploy `exercise-demo` from the `backend`
  workdir with `--no-verify-jwt`; the function validates the user's access token
  with Supabase Auth before calling AscendAPI. Do not enter the RapidAPI key in
  Chrome options or Flutter configuration.
- For a smoke test use **Flat barbell bench press**, **Push-ups** or **Plank**.
  Names without a reviewed match still work in routines. AscendAPI's
  demonstration coverage is separate from the 71-entry Myfit picker.
- AscendAPI Basic serves watermarked media. The function fetches fresh CDN
  links for each preview and leaves the saved routine document unchanged.

## Full-page editor (0.2.2)

The toolbar popup is taller. Choose **Open in tab** in the header to use the
whole browser window. Any unsaved routine edits move to that tab without being
pushed to Supabase. Use **Push Routine to Mobile** there to save and sync.

When an entry says only **biceps** or **hammer curls**, **View exercise** offers
the supported dumbbell and cable variants. Preview either video, then choose
**Use this exercise in the routine** if it matches the intended movement.
The Flutter preview also offers these choices. For a combined incline or
decline bench press name, both clients label the supported neutral-grip
dumbbell movement as a related demonstration. Previewing a related movement
does not change the exercise in the routine.

In Flutter, a missing demonstration also offers **Search demonstrations**.
Search by a short exercise name in English and check the listed equipment
before tapping a result. The trial plan only returns exercises it includes.

## Exercise picker (0.2.5)

Select **Choose exercise** inside any block to browse the same exercise list
as Flutter. Filter by muscle group or search by name. Selecting an entry
fills the name and group while retaining the sets, reps and load. You can
still type a custom exercise directly in the editor.
