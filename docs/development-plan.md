# ENTUR development plan

This project is delivered in verifiable stages. A repository scaffold or successful CI run is not proof that streaming, authentication, downloads, or release builds are production-ready.

## Stage 1 — Foundation

- Repository structure and contribution rules.
- Web and Android build scaffolds.
- Shared API/data contracts.
- Supabase migration history and Edge Function source.
- CI checks and secret-handling documentation.

## Stage 2 — Backend

- Verify the existing Supabase schema and RLS policies.
- Implement authenticated catalogue APIs.
- Implement owner/moderator authorization.
- Implement device registration and the 10-device limit.
- Connect both VoidDrive accounts through server-side secrets.
- Implement file discovery, metadata verification, signed playback URLs, and upload URL workflows.

## Stage 3 — Web/PWA

- Responsive home, explore, search, movie, and series pages.
- Supabase authentication and user account pages.
- Watch history, continue watching, and watchlist.
- HTML5 player with manual quality selection.
- Explicitly omit web downloads.

## Stage 4 — Android

- Phone, tablet, and Android TV navigation.
- Media3 player and remote/D-pad support.
- Device-specific preferences.
- Secure app-private offline downloads and expiry/online validation.
- Offline playback without ads.

## Stage 5 — Testing and public beta

- Unit, integration, and end-to-end tests.
- Real device testing across phone, tablet, and Android TV.
- Video seek/range, signed URL, and concurrent playback tests.
- Accessibility, performance, and security review.
- Public beta GitHub Release and web deployment.

## Release discipline

- Keep `main` buildable.
- Use pull requests or small, reviewable commits for significant changes.
- Do not publish a release until the corresponding artifacts have passed CI and manual smoke tests.
- Never include production secrets or signing credentials in source archives or build logs.
