# Music App

Flutter client for the Music App music service. The Dart package remains named
`frontend` because that is the import name used by the app's libraries.

## Configure the API

API, share, Supabase, Google OAuth, and Firebase web configuration are read
from the ignored `frontend/.env` file at build time. It is JSON for Flutter's
`--dart-define-from-file`. The checked-in `.env.example` lists every key. The
current `.env` contains the API host previously configured in the app, which
is a temporary ngrok address; replace it with production URLs before
releasing:

```powershell
flutter build web --dart-define-from-file=.env
flutter build apk --dart-define-from-file=.env
```

`API_BASE_URL` should include `/api`. `SERVER_URL` is the backend origin used
for media URLs. `SHARE_BASE_URL` is optional and defaults to the API host.
`.env` is ignored by git. These client configuration values are compiled into
the app; never put private server credentials or service-role keys in it.
Android Firebase also requires `android/app/google-services.json`; Dart
defines do not replace that platform configuration.

Run locally with the same configuration:

```powershell
flutter run --dart-define-from-file=.env
```

Track sharing uses the current website URL in web builds and a `musicapp://`
app link on Android and iOS. To include a web fallback in mobile shares, set
`SHARE_BASE_URL` to the Flutter website's public URL in `.env`.

For local testing, use the website address reachable from the phone (for
example, the development machine's LAN address) rather than `localhost`.

For local development, use a host reachable from the selected device. Android
emulators generally use `http://10.0.2.2:8000/api`; a physical device needs the
development machine's LAN address; web can use `http://127.0.0.1:8000/api`.
The backend must allow the web app's origin through its CORS configuration.
Verified HTTPS links that automatically open the installed app also require
Android App Links/iOS Universal Links domain association files for the deployed
website.

## Checks

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --debug --dart-define-from-file=.env
flutter build web --dart-define-from-file=.env
```
