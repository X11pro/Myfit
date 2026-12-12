# Exercise demonstrations

Add on-demand exercise previews to the weekly editor, workout logger, and Chrome
routine builder. Keep the stored routine format unchanged. A Supabase Edge
Function authenticates requests and resolves reviewed names to AscendAPI IDs;
unknown or ambiguous exercises get an unavailable state. Only the function
holds the RapidAPI key. Use the returned thumbnail and MP4 directly, without
persisting rotating URLs or loading videos until requested.

Validate authenticated provider coverage, Flutter analysis/tests, Chrome syntax
and the preview success/unavailable paths. Document the secret and deployment.

Follow-up: add verified matches for more of the built-in workout catalog and
make unmatched names searchable from the mobile preview. Search results show
the provider's exercise and equipment; previewing does not edit the workout.
