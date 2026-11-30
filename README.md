# Drift — Vehicle Care AI Car Companion

A minimalist, dark-studio Flutter mobile application for managing multiple vehicles, repair checkup reminders, repair session costs with 6-month spend trends, manual document renewals (PUC, Insurance, Driving Licence), and Gear — a dedicated, account-scoped AI car assistant.

## Download

**[Download the latest APK](https://github.com/hellosumitsaha-dot/Drift---Vehicle-Care-AI-Car-Companion/releases/latest)** — Android 7.0+ (minSdk 24)

1. Open the release page on your Android phone and download `Drift-v*.apk`.
2. Allow installs from your browser/file manager when prompted.
3. Open the file and install.

Each release includes a `.sha256` file so you can verify the download.

## Build from source

```bash
flutter pub get
flutter build apk --release
```

Release builds are signed with a local keystore (`android/key.properties`); the keystore and passwords are never committed. Without them the build falls back to debug signing.
