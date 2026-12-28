# ENTUR

ENTUR movies and series — Flutter app (Android, iOS, Web) backed by Supabase.

## Build a release

GitHub → **Actions** → **Release** → **Run workflow** → enter a version (e.g. `0.1.0`).

This builds and attaches to a GitHub Release (`v<version>`):

- `ENTUR.apk` — Android release APK
- `ENTUR-unsigned.ipa` — iOS app (unsigned, needs signing before install)
- `ENTUR-web.zip` — Web build, ready to upload to Cloudflare Pages

## Deploy web to Cloudflare Pages

Option A — automatic (recommended): add these repo secrets under
**Settings → Secrets and variables → Actions**:

- `CLOUDFLARE_API_TOKEN` — API token with **Account → Cloudflare Pages → Edit**
- `CLOUDFLARE_ACCOUNT_ID` — your Cloudflare account ID

Then every Release run also deploys `build/web` to the `entur` Pages project
(`entur.pages.dev`). Create the Pages project once in the Cloudflare dashboard
(Workers & Pages → Create → Pages → Upload assets, name it `entur`), or let
Wrangler create it on first deploy.

Option B — manual: download `ENTUR-web.zip` from the GitHub Release and upload
it in Cloudflare → Workers & Pages → `entur` → Deployments → Upload new version.

> After deploying, add your Pages URL (e.g. `https://entur.pages.dev`) to
> Supabase → Authentication → URL Configuration → Redirect URLs so Google
> sign-in works on web.

## Notes

- The APK is signed with a temporary debug key that changes every build, so
  uninstall the old app before installing a new one. Add a permanent keystore
  before public release.
- The IPA is unsigned and cannot be installed without signing (e.g. AltStore,
  Sideloadly, or an Apple Developer account).
- Platform scaffolding (android/ios/web folders) is generated in CI with
  `flutter create` — it is not committed to this repo. `tool/platforms.py`
  patches the generated files (INTERNET permission, `entur://login-callback`
  deep link, app label).
