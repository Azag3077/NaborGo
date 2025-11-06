# Building the app locally (Debug & Release)

This README contains concise, PowerShell-friendly instructions to build the Flutter app for local debug and for release (signed AAB/APK) including flavor usage, keystore setup, fingerprint verification, and optional Play Console upload.

## Prerequisites

- Flutter SDK installed and on PATH (tested on Windows).
- Android SDK + Android Studio (build tools and platform tools).
- Java JDK (for Gradle/keytool).
- A connected Android device or emulator for `flutter run`.
- If you build a signed release: your upload keystore (JKS) and a `keystore.properties` file or equivalent environment variables.

## Repository basics

- Current branch used for builds: `stabilize-app` (or whichever branch you have checked out).
- Flavor names used in this project:
	- `dev` -> applicationId `com.inchperfy.naborgo.dev`
	- `prod` -> applicationId `com.inchperfy.naborgo`

Run these once after checking out:

```powershell
# from project root
flutter pub get
```

## Debug builds

Run on a connected device or emulator:

```powershell
# Run the dev flavor in debug mode on the default device
flutter run --flavor dev -d all

# Or build an unaligned debug APK for distribution on a device:
flutter build apk --debug --flavor dev

# Install the debug APK onto the first connected device (optional)
flutter install --flavor dev
```

Notes:
- Debug builds use the debug keystore managed by the SDK. The debug SHA-1 will be printed by the Gradle signing report.

## Signing setup (release)

This project looks for `android/keystore/keystore.properties` by default. If you keep keystore values outside the repo (recommended), you can set the properties as environment variables for PowerShell instead.

Example `android/keystore/keystore.properties` (DO NOT commit to VCS):

```
storeFile=C:\\Users\\YourUser\\Documents\\naborgo-upload.jks
storePassword=your_store_password
keyAlias=upload
keyPassword=your_key_password
```

PowerShell environment variable alternative (one-time in your shell):

```powershell
$env:KS_PATH = 'C:\\Users\\YourUser\\Documents\\naborgo-upload.jks'
$env:KS_PASS = 'your_store_password'
$env:KEY_ALIAS = 'upload'
$env:KEY_PASS = 'your_key_password'
```

The Gradle script shipped in this repo also looks in several candidate locations for `keystore.properties` (for example `android/keystore/keystore.properties`, `keystore/keystore.properties`, `../keystore/keystore.properties`).

# Build signed AAB (recommended for Play)

Make sure keystore is available (via `android/keystore/keystore.properties` or env vars above). Then run.

Pass build-time values with `--dart-define` (universal) or, if your Flutter/tooling supports it, with `--dart-define-from-file`.

```powershell
# Example — single define (works on any Flutter version):
flutter build appbundle --release --flavor prod --dart-define=BASE_URL=https://api.naborgo.com/

# Optional — from-file (convenient when you have many defines and your Flutter version supports it):
flutter build appbundle --release --flavor prod --dart-define-from-file=dart-defines/prod.json

# Output (example):
# build/app/outputs/bundle/prodRelease/app-prod-release.aab
```

If you don't use `--dart-define-from-file` or your Flutter version doesn't support it, use the single `--dart-define=KEY=VALUE` form shown above.

## Build signed APK (alternative)

```powershell
flutter build apk --release --flavor prod
# Output: build/app/outputs/flutter-apk/app-prod-release.apk (or similar)
```

## Verify signing and fingerprints

To list SHA-1 fingerprints for all variants run the Gradle `signingReport`.

```powershell
cd android
# On Windows PowerShell
.\\gradlew signingReport
```

To inspect your JKS directly (and view the SHA-1 of the upload key):

```powershell
# replace path and alias accordingly
keytool -list -v -keystore "C:\\Users\\YourUser\\Documents\\naborgo-upload.jks" -alias upload
```

Copy the SHA-1 value that you get and add it to Firebase for the appropriate Android app (flavor-specific app). Then re-download `google-services.json` and place it under the correct flavor folder:

- `android/app/src/dev/google-services.json`
- `android/app/src/prod/google-services.json`

If Firebase does not automatically create the `oauth_client` entry, create an Android OAuth client in Google Cloud Console (use package name + SHA-1) and re-download the JSON.

## Optional: upload AAB to Google Play using Gradle Play Publisher

If you want the project to upload an AAB automatically, you need a Play Console service account JSON with the right permissions.

1. Create a service account in the Play Console or Google Cloud and grant it `Release Manager` (or appropriate) permissions on your app.
2. Save the JSON to your machine (for example `C:\\Users\\YourUser\\play-service-account.json`).
3. Set the path in the Gradle config or environment. The project reads the path via the plugin configuration; you can also export an env var (PowerShell example):

```powershell
$env:PLAY_SERVICE_ACCOUNT_JSON = 'C:\\Users\\YourUser\\play-service-account.json'
```

4. Then run the Gradle task to publish to the internal track (from `android` directory):

```powershell
cd android
.\\gradlew publishProdReleaseBundle
```

Note: you must ensure the service account has the right Play Console access and that the package name and signing certificate match what's configured in Play.

## Troubleshooting

- "keystore password was incorrect" — verify `keystore.properties` values or re-check environment variables. Use `keytool` to verify the keystore and alias.
- `ApiException: 10` (Google Sign-In) — typically a SHA-1/package mismatch. Re-run `signingReport`, add the SHA-1 to Firebase for the correct app, create the Android OAuth client if needed, and re-download `google-services.json` into the matching flavor folder.
- Gradle not finding `keystore.properties` — ensure one of the expected paths exists or set the environment variables (see above).

## Security & repo hygiene

- Never commit keystore files or passwords to version control. Add `android/keystore/keystore.properties` to `.gitignore` (already ignored in this repo).
- If you need CI automation, store secrets in your CI provider's secret store and inject them at build time.

## Quick checklist

- [ ] `flutter pub get`
- [ ] Add `android/keystore/keystore.properties` or set environment variables
- [ ] Run `.\\gradlew signingReport` and confirm SHA-1
- [ ] Add SHA-1 to Firebase & re-download `google-services.json` if needed
- [ ] `flutter build appbundle --release --flavor prod`

---
If you'd like, I can now:
- verify `google-services.json` contents for `oauth_client` entries and re-generate if needed,
- or run the Gradle Play Publisher upload once you provide or configure the Play service account JSON.


## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Project Design Link
https://www.figma.com/design/Cx5Dws91Egumi30modoOeR/Work-For-Me?node-id=3198-7843&p=f&t=pZHysKyD41kZn75d-0
