# ENTUR

ENTUR is a Mizo-language streaming platform for movies and series.

> **Development status:** Active early implementation. The web app foundation, Supabase catalogue/auth integration, protected playback endpoint, native Android shell, and CI/release workflows are in the repository. This is not yet a public beta or production-ready service; several core features remain under development and real video playback must be validated with provider files.

## Confirmed product requirements

- Mizo-dubbed content only. No subtitles or alternate audio tracks.
- Responsive web app for desktop, mobile browsers, and installable PWA.
- Native Android app for phones, tablets, and Android TV.
- Supabase for authentication, catalogue data, profiles, roles, device records, watch history, and application metadata.
- VoidDrive for video storage and delivery, with API credentials held only in Supabase Vault and trusted backend code.
- Manual video quality selection: 240p (LOW), 480p (SD), and 720p (HD).
- Android-only offline downloads, stored in app-private storage.
- Maximum 10 registered devices per account.
- Public source repository with automated checks and versioned releases.

## Repository layout

- `apps/web` — Next.js web app and PWA.
- `apps/android` — Kotlin Android app (phone, tablet, Android TV).
- `supabase` — database migrations, Edge Functions, and local Supabase configuration.
- `packages/shared` — shared TypeScript contracts (being expanded).
- `.github/workflows` — CI and release automation.
- `docs` — architecture, setup, security, and operations guides.

## Implemented foundation

- Live published movie and series catalogue queries from Supabase.
- Email/password sign-in and account creation UI; Google OAuth entry point (requires provider configuration in Supabase).
- Movie/episode player route with manual available-quality selection.
- Protected playback URL issuance through the Supabase `video-access` Edge Function.
- Watch progress persistence and movie watchlist interaction in the web player.
- Account page for watch history, watchlist, and registered-device overview.
- Role-protected movie/series draft metadata editor at `/admin`.
- PWA manifest and app-shell service worker (does not cache video files).
- Native Android Compose application foundation and Media3 dependencies.
- GitHub Actions workflows for web checks, Android debug builds, and tagged test APK releases.

## Still required before public beta

- Complete admin workflows: poster upload, VoidDrive signed uploads, verification, editing, seasons/episodes, publishing, and audit history.
- Verify live VoidDrive response formats, signed URL expiry, Range requests, CORS, seeking, and concurrent playback.
- Complete web player controls, responsive polish, and end-to-end tests.
- Complete Android Supabase authentication, catalogue, Media3 player, device registration, remote navigation, and secure offline download manager.
- Implement offline expiry validation and 50-day renewal behavior.
- Configure Google OAuth, web hosting, production environment variables, and Android release signing.
- Test on real Android phones, tablets, Android TV devices, and mobile/desktop browsers.
- Security review of RLS, role assignment, device-limit enforcement, and public beta readiness.

## Getting started

See [developer setup](docs/setup.md), [architecture](docs/architecture.md), and [the development plan](docs/development-plan.md).

Never commit API keys, passwords, signing keys, service-role keys, or production credentials. Use local environment files (ignored by Git) and GitHub/Supabase secret stores.

## Releases

Public Android test builds and stable releases will be published through [GitHub Releases](https://github.com/tscolney44/ENTUR/releases) after build and device testing workflows are validated. Unsigned debug APKs are development artifacts, not production releases.

## License

A license will be selected before public distribution of source code. Until then, no additional permissions are granted beyond the rights provided by applicable law.
