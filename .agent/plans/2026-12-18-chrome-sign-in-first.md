# Killogram Chrome: sign in on first launch

## Goal

Users open the extension and sign in with their Killogram email and one-time
code. They never enter project settings. The maintainer packages the extension
with the same public Supabase connection values as the mobile app.

## Implementation

- Generate the bundled connection from local Flutter defines, rejecting
  privileged keys. Keep the generated connection out of Git.
- Remove the user-facing configuration page. Keep legacy sessions only when
  their saved project matches the bundled project.
- Update the installation instructions and bilingual user guides.

## Verification

- Load the packaged extension in Chromium with a fresh profile: the first view
  is email sign-in. Exercise OTP and routine loading with fixture responses.
- Reload with a legacy session for the same and a different project.
- Verify the release ZIP contains the bundled connection, permission for its
  exact project and no connection settings page.

## Results

- The actual ZIP opened directly at email sign-in in a fresh Chromium profile.
- OTP, routine save and both legacy session branches passed with browser
  fixtures. The live project's settings endpoint accepted the packaged public
  key and confirmed email auth is enabled.
- The bilingual PDF/PNG guides and the Chrome promotional capture were refreshed.
