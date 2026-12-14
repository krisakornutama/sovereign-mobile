# Sovereign Mobile

Flutter companion app for [Sovereign Origin](https://github.com/krisakornutama/sovereign-origin).
Material 3. Android and iOS.

## Features
- Login (username/password -> JWT from the core API)
- Dashboard (system health, alert count, device count)
- Alerts list, device list with relay toggle
- Telemetry, refreshed every 10 seconds
- Offline cache: the last data stays visible without a connection
- Tools: crisis mode, energy, reminders, code scan, photo, location, voice
- Theme (light/dark/system), text size and high contrast

Not included: MFA login (use the web dashboard) and biometric unlock.

## Run
```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://<host>:3001
```

## Build APK
```bash
flutter build apk --release --dart-define=API_BASE_URL=http://<host>:3001
```
The APK needs the `INTERNET` permission and `android:usesCleartextTraffic="true"`
to reach an HTTP API on the local network. Both are set in
`android/app/src/main/AndroidManifest.xml`.

## Platform files
This repo keeps `lib/`, `pubspec.yaml` and the Android manifest and Gradle files.
Launcher icons, the iOS project and the Gradle wrapper are not committed.
Generate the missing platform files with:
```bash
flutter create --platforms=android,ios .
```

## Optional: push notifications and crash reporting
Both stay off until you add config. The app runs normally without them.
- Firebase: create a project at https://console.firebase.google.com, add an
  Android/iOS app, put `google-services.json` / `GoogleService-Info.plist` in
  `android/app` / `ios/Runner`, then run `flutterfire configure`. The device
  token appears in Settings -> Push notifications.
- Sentry: create a project at https://sentry.io and build with
  `--dart-define=SENTRY_DSN=<your dsn>`.

## Notes
- API base URL defaults to `http://localhost:3001`; override with `API_BASE_URL`.
- Login errors show the HTTP status code, for example `Invalid credentials (HTTP 401)`.
- Cache keys (`health`, `alerts`, `devices`, `telemetry`, ...) live in
  `lib/services/cache_service.dart`.
