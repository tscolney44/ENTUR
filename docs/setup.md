# Developer setup

## Web app

1. Install Node.js 20.11 or newer.
2. Copy `apps/web/.env.example` to `apps/web/.env.local`.
3. Set the Supabase project URL and publishable key in that local file.
4. From the repository root run `npm install`, then `npm run dev`.
5. Open the local URL printed by Next.js.

The publishable key is designed for client use. Never put a Supabase service-role key or VoidDrive API key in a `NEXT_PUBLIC_*` variable.

## Supabase

The production project is `flyokmtmjnvihtfjowag`. Migrations are tracked in `supabase/migrations`. Edge Function source is in `supabase/functions`.

The VoidDrive credentials are stored in Supabase Vault under:

- `VOIDDRIVE_240_API_KEY`
- `VOIDDRIVE_480_720_API_KEY`

The `video-access` Edge Function retrieves the appropriate credential through a database function that only grants execution to `service_role`. Deploy the function after reviewing it:

```sh
supabase functions deploy video-access
```

The Supabase Edge Function runtime supplies its project URL and service-role environment variables. Do not add these credentials to the web app.

## Current integration boundary

The web catalogue reads published rows using Row Level Security. Playback requires a signed-in user and a ready video-file record linked to published content. Provider URL response shape, signed URL lifetime, HTTP Range behavior, and CORS must be tested against real VoidDrive files before public beta.
