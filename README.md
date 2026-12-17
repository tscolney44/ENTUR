# ENTUR

ENTUR is a Mizo-language streaming platform for movies and series.

> **Project status:** Initial repository setup. This repository is being built in stages; it is not yet a production-ready streaming service.

## Product goals

- Mizo-dubbed content only. No subtitles or alternate audio tracks.
- Responsive web app for desktop, mobile browsers, and installable PWA.
- Native Android app for phones, tablets, and Android TV.
- Supabase for authentication, catalogue data, user profiles, watch history, and application metadata.
- VoidDrive for video storage and delivery, with API credentials held only in trusted server-side environments.
- Manual video quality selection: 240p (LOW), 480p (SD), and 720p (HD).
- Android-only offline downloads, stored in app-private storage.
- Public source repository with automated checks and versioned releases.

## Repository layout

The planned monorepo structure is:

- `apps/web` — Next.js web app and PWA.
- `apps/android` — Kotlin Android app (phone, tablet, Android TV).
- `supabase` — database migrations, Edge Functions, and local Supabase configuration.
- `packages/shared` — shared TypeScript contracts and validation.
- `.github/workflows` — CI and release automation.
- `docs` — architecture, setup, security, and operations guides.

## Getting started

The application packages are being added incrementally. Start with [the architecture overview](docs/architecture.md) and [the development plan](docs/development-plan.md).

Never commit API keys, passwords, signing keys, service-role keys, or production credentials. Use local environment files (ignored by Git) and GitHub/Supabase secret stores.

## Releases

Public Android test builds and stable releases will be published through [GitHub Releases](https://github.com/tscolney44/ENTUR/releases) after build and device testing workflows are in place.

## License

A license will be selected before public distribution of source code. Until then, no additional permissions are granted beyond the rights provided by applicable law.
