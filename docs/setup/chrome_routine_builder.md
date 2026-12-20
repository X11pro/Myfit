# Killogram Routine Builder for Chrome

The extension lets a signed-in Killogram user build weekly gym routines from a desktop browser. It syncs its routine library with the mobile app through Supabase.

## Prerequisites

- The migration `backend/supabase/migrations/20261117_000004_workout_routines.sql` has been applied to the linked Supabase project.
- Email OTP is enabled in Supabase Auth.
- The Flutter app is run with `SUPABASE_URL` and `SUPABASE_ANON_KEY` configured.

## Package before distribution

From the repository root, run:

```sh
python3 scripts/chrome/build_extension.py --zip "$HOME/Downloads/Killogram-Chrome.zip"
```

The builder reads the same public connection values as the iPhone app from
`mobile/fitness_app/dart_defines.local.json` by default. Use `--config PATH` to
select another deployment. It accepts a Supabase publishable key or a legacy
`anon` key for that project, rejects privileged keys, and limits the release
ZIP's host permission to the configured project. Only the two public client
values are included; do not use a service-role key.

Upload the ZIP as a new item or an update in the
[Chrome Developer Dashboard](https://chrome.google.com/webstore/devconsole).
The package and store listing are submitted for review separately from building
the ZIP. Once published, users can install directly from the Chrome Web Store.

## Load locally in Chrome

Unzip the release package into a stable folder. To load the source checkout
instead, run `python3 scripts/chrome/build_extension.py --configure-source`
first. This prepares a local `connection.json` that is ignored by Git.

1. Open `chrome://extensions`.
2. Enable **Developer mode**.
3. Select **Load unpacked**.
4. Select the extracted folder (or the configured
   `extensions/myfit-routine-builder` source folder). Choose the folder with
   `manifest.json` and `connection.json`.
5. Pin **Killogram** from Chrome's extensions menu. Look for the
   mint Killogram **K** on the toolbar and in the editor.

## Sign in and sync

1. Open **Killogram**. On **Sign in to sync**, enter the same email used in the
   mobile app and select **Send code**. The connection is already configured.
2. Enter or paste the email code and select **Verify and continue**.
3. Create/edit routines and select **Push Routine to Mobile** (`Ctrl+S` or
   `⌘S`). **Cloud saved** means Supabase accepted the save; in the mobile app,
   use **Reload routines** to fetch it.

After updating the source, reload the unpacked extension from `chrome://extensions`
and reopen any editor tab. Version `0.2.6` keeps an existing session if it was
for the same project; it removes the old manually saved configuration. A
session for a different project is discarded before sign-in.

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
Workout. The preview loads only on demand and requires a signed-in Killogram
session. The app shows the provider thumbnail and lets you play its MP4.

- Configure `RAPIDAPI_KEY` as a Supabase Edge Function secret on the same
  project used by both clients. Deploy `exercise-demo` from the `backend`
  workdir with `--no-verify-jwt`; the function validates the user's access token
  with Supabase Auth before calling AscendAPI. Keep the RapidAPI key out of
  the Chrome package and Flutter configuration.
- For a smoke test use **Flat barbell bench press**, **Push-ups** or **Plank**.
  Names without a reviewed match still work in routines. AscendAPI's
  demonstration coverage is separate from the 71-entry Killogram picker.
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
