# ENTUR Web

Next.js App Router application for desktop, mobile browser, and installable PWA.

## Local development

From the repository root:

```sh
cp apps/web/.env.example apps/web/.env.local
npm install
npm run dev
```

Set `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY` in the local environment file. Use only the public publishable/anon key here.

## Current implementation

- Published movie and series catalogue reads from Supabase.
- Email/password sign-up and sign-in UI, plus Google OAuth entry point.
- Movie/episode player route with manual quality choices from the protected Edge Function.
- Authenticated playback URL request through the `video-access` Edge Function.
- Watch progress and movie watchlist interactions.
- Account page for watch history, list, and registered devices.
- Role-gated draft metadata editor at `/admin`.
- PWA manifest and app-shell caching only. Video files are never cached by the service worker.

## Still in progress

Poster/backdrop delivery, full admin upload/publish workflows, robust player controls, series watchlist, account/device management actions, production hosting, accessibility and end-to-end QA.

CI validates the web workspace on pull requests before changes are merged.
