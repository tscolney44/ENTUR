# ENTUR Android

Native Android application for phones, tablets, and Android TV.

## Build

Requires JDK 17 and Gradle 8.10.2.

```sh
cd apps/android
gradle assembleDebug
```

The debug APK is written to `app/build/outputs/apk/debug/`.

## Current status

This is the native Compose application foundation. The catalogue, Supabase authentication, Media3 playback, device registration, admin workflows, and private offline-download manager are being implemented in subsequent stages. Do not treat this scaffold as a finished streaming app.
