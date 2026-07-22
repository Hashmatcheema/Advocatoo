# Production Readiness — audit of 2026-07-23

## Verified green

| Check | Result |
|---|---|
| `flutter analyze` | 0 issues |
| `flutter test` | 111/111 passing |
| `flutter build apk --release` | ✅ builds; APK permissions verified with `aapt` (INTERNET present) |
| Release artifact size | 73 MB as a fat APK — ship `flutter build appbundle` to Play (per-device ~25 MB), or `--split-per-abi` for direct APK installs |
| Release `INTERNET` permission | **fixed** — was missing (court sync would have silently failed in any release build; Flutter only injects INTERNET in debug) |
| `tel:` / `https:` package visibility (Android 11+) | **fixed** — added `<queries>` entries so "Call client" and WhatsApp links work in release |
| iOS permission strings | **fixed** — camera, photo library, Face ID added to Info.plist |
| App label | **fixed** — "advocatoo" → "Advocato" (Android label + iOS display name) |

## Remaining gaps — need founder decisions before store upload

1. **Application ID is still `com.example.advocatoo`** (`android/app/build.gradle.kts`).
   Google Play rejects `com.example.*`. Pick the real reverse-domain id
   (e.g. `pk.advocato.app`) and set `applicationId` — do this **before** the
   first Play upload; changing it later means a brand-new app listing.
   The iOS bundle id should be chosen to match.
2. **Release signing uses the debug keystore** (TODO in `build.gradle.kts`).
   Generate an upload keystore, reference it via `key.properties`
   (never commit the keystore/passwords), and wire `signingConfigs.release`.
   Flutter docs: https://docs.flutter.dev/deployment/android#signing-the-app
3. **App icon + splash icon are Flutter defaults.** Add brand icons via
   `flutter_launcher_icons` (one config generates Android + iOS sets).
4. **Version** is `1.0.0+1` in pubspec — bump `+build` on every store upload.
5. **Privacy policy** — Play Console requires one (the app collects
   CNIC + client data; it stays on-device, which the policy should state).
   Also complete the Play "Data safety" form accordingly.
6. **Court-sync endpoints are third-party government services** with no SLA.
   The app already degrades gracefully (retry cards, persisted results), but
   expect breakage when DSJ/LHC change markup/keys — keep the contracts in
   `court_sync_service.dart` easy to hot-fix.
7. **Backups**: local zip export exists; there is no cloud backup. Fine for
   v1.0 if the FAQ/store listing say so honestly (they do).

## Performance posture (why the app stays light)

- Home renders from **one** aggregated SQL stream (`watchCaseListItems`) —
  no per-card queries.
- Case detail loads tab content lazily; tab-count badges use SQL `COUNT`
  streams; folder image counts come from one grouped query.
- Court Sync tabs are keep-alive (no re-init on tab switch), dropdown item
  lists are cached, and the results list only rebuilds when results change.
- The only blur in the app is the bottom nav bar (single BackdropFilter).
- Note: judge performance in `--release`/`--profile` only — debug-mode jank
  (shader compilation, asserts) is not representative.
