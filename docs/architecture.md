# ENTUR architecture

## System overview

ENTUR is a public-facing streaming product with a trusted backend boundary. Web and Android clients must never receive VoidDrive API keys or Supabase service-role credentials.

### Clients

- **Web/PWA:** Next.js, responsive desktop and mobile layouts, HTML5 video playback, manual quality selection. Browser downloads are disabled.
- **Android:** Kotlin with AndroidX Media3. Supports phone, tablet, and Android TV form factors. Offline video is limited to native Android and stored in app-private storage.

### Backend

- **Supabase Auth:** Google and email/password authentication.
- **Supabase Postgres:** catalogue, profiles, roles, registered devices, watch history, watchlist, playback preferences, and download records.
- **Supabase Storage:** posters and backdrops.
- **Supabase Edge Functions / trusted server code:** authorization, device registration, VoidDrive API calls, signed playback URL issuance, upload URL issuance, and download entitlement checks.
- **Supabase Vault:** encrypted storage for server-side secrets.

### Video storage

Two VoidDrive accounts are used by quality tier:

| Account | Video qualities |
| --- | --- |
| Account 1 | 240p |
| Account 2 | 480p and 720p |

Store stable VoidDrive file IDs and account identifiers in the database. Do not store expiring download URLs as permanent catalogue data. Request a fresh signed URL when playback or download begins.

## Catalogue and playback rules

- All catalogue content is Mizo-dubbed.
- No subtitle tracks or alternate audio tracks.
- A published movie or episode must have a verified 240p file.
- 480p and 720p are optional and may be added later.
- The player displays only available qualities and always offers manual selection.
- Web/PWA streaming only; no web video-download feature.
- Native Android offline downloads are private to the app and must not show ads during offline playback.

## Identity and device policy

- Anonymous visitors may browse/search but cannot stream.
- Authenticated users may stream, keep watch history, and use their watchlist.
- Maximum 10 registered devices per account, enforced by trusted backend logic.
- Owner and moderator permissions must be enforced server-side and by database policies; never trust client-supplied role metadata.

## Security boundaries

- Never expose VoidDrive keys, Supabase service-role keys, or signing keys to browser or Android bundles.
- Do not commit real credentials, access tokens, keystores, or production data.
- Public repository contents must be safe for anyone to inspect.
- Keep RLS enabled on exposed user-data tables and test authorization paths.
- Signed video URLs should be short-lived where provider capabilities permit; verify actual provider expiry behavior before relying on it.

## Delivery

GitHub Actions will run lint/type checks/tests and build release artifacts. Releases must be created only from tagged, reviewed commits after the relevant platform builds pass.
