# VChat

A real-time one-to-one chat app built with Flutter. Users sign up, find other users, start a chat and message in real time, with typing indicators, read state, push notifications and an offline cache.

The app talks to a separate backend (REST + Socket.IO). This repo holds only the Flutter client.

## Features

- **Auth** - register and log in, with server errors shown under the related field. The session is stored securely and the user is logged out automatically when it expires.
- **Users** - browse users and start a new chat.
- **Chats** - chat list with live updates, unread counts and search.
- **Messaging** - real-time send and receive over Socket.IO, typing indicators and read state.
- **Profile** - view and edit the username.
- **Push notifications** - Firebase Cloud Messaging plus local notifications.
- **Offline cache** - chats, users and profile are cached in Hive and refreshed in the background.
- **Localization** - English and Spanish.
- **Update check** - compares the installed version with the backend's latest version.

## Tech stack

| Concern | Package |
|---|---|
| State management | `flutter_bloc` (Cubits) |
| Dependency injection | `get_it` |
| Networking | `dio` with token, retry and session-expiry interceptors |
| Real-time | `socket_io_client` |
| Functional error handling | `fpdart` (`Either<Failure, T>`) |
| Local cache | `hive`, `hive_flutter` |
| Secure / simple storage | `flutter_secure_storage`, `shared_preferences` |
| Push | `firebase_core`, `firebase_messaging`, `flutter_local_notifications` |
| JSON models | `json_annotation` + `json_serializable` |
| Config | `flutter_dotenv` |

## Project structure

The app follows a feature-first clean architecture: each feature has `data`, `domain` and `presentation` layers.

```
lib/
├── core/                 # App-wide infrastructure
│   ├── constants/        # URLs, enums, validators, debug-only dev credentials
│   ├── di/               # get_it locator and the global Cubit providers
│   ├── exceptions/       # Failure types and backend error-code parsing
│   ├── extensions/       # Theme, date and error-localization extensions
│   ├── helpers/          # Navigation, permissions, lifecycle, FCM background handler
│   ├── interceptors/     # Dio token, retry and session-expiry interceptors
│   ├── routes/           # onGenerateRoute, route args, navigator key
│   ├── services/         # API, socket, storage, Hive, push, update
│   └── themes/           # Colors, typography, spacing tokens (AppSpacing/AppRadius/AppSizes)
├── features/
│   ├── auth/             # Login and register
│   ├── chat/             # Chat list, chat detail, start chat
│   └── user/             # User list and profile
│       ├── data/         # Models (json_serializable), data sources, repository impls
│       ├── domain/       # Entities and repository contracts
│       └── presentation/ # Cubits, views, widgets
├── shared/               # Code used by more than one feature
│   ├── data/ domain/     # App update check
│   ├── others/           # Snackbars, popups, listeners (e.g. session end)
│   └── presentation/
│       ├── cubits/       # Locale, update
│       ├── views/        # Splash
│       └── widgets/      # Shared UI kit (see below)
├── l10n/                 # ARB files and generated localizations
├── firebase_options.dart
└── main.dart
```

## Getting started

### Prerequisites

- Flutter 3.44 (stable) / Dart `^3.10.1`
- Xcode (iOS) and/or Android Studio (Android)
- A running instance of the VChat backend

### 1. Install dependencies

```bash
flutter pub get
```

### 2. Configure the environment

Copy the example file and point it at your backend:

```bash
cp .env.example .env
```

| Key | Description |
|---|---|
| `BASE_URL` | Backend root URL, e.g. `https://api.example.com`. REST calls go to `<BASE_URL>/api/`, the socket connects to `<BASE_URL>`. |

> `.env` is bundled into the app as an asset, so anything in it can be read from the installed app. Keep only public values (like the backend URL) there, never secrets.

### 3. (Optional) Prefill the login form in debug builds

```bash
cp config/dev.example.json config/dev.json   # gitignored
```

Fill in `DEV_NAME`, `DEV_EMAIL` and `DEV_PASSWORD`, then run with:

```bash
flutter run --dart-define-from-file=config/dev.json
```

These values compile to empty strings in profile and release builds, so they cannot ship.

### 4. Firebase

The Firebase config (`lib/firebase_options.dart`, `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`) is committed and points at the project's Firebase app. To use your own Firebase project, regenerate it:

```bash
flutterfire configure
```

### 5. Run

```bash
flutter run
```

## Development

### Code generation

Models use `json_serializable`. After changing a model, regenerate the `*.g.dart` files:

```bash
dart run build_runner build --delete-conflicting-outputs
```

### Localization

Strings live in `lib/l10n/app_en.arb` (template) and `lib/l10n/app_es.arb`. Localizations are generated automatically on build (`generate: true`), or manually with:

```bash
flutter gen-l10n
```

Untranslated keys are written to `l10n_errors.txt`.

### Tests and analysis

```bash
flutter analyze
flutter test
```

Tests live in `test/` and mirror the `lib/` layout (`core/`, `features/`, `shared/`).

### UI conventions

Build screens from the shared kit in `lib/shared/presentation/widgets/` instead of raw Material widgets:

- `AppScaffold`, `AppAppBar`, `AppBodyColumn` for layout
- `AppButton` for buttons (it already wraps `Semantics`)
- `AppTextField`, `AppDropdownField` for inputs
- `AppLoader`, `AppErrorView`, `AppEmptyView`, `AppSyncBanner` for screen states
- Text widgets in `widgets/text/` (`BodyText`, `TitleText`, `HeadlineText`, `LabelText`, ...) and their static style accessors, e.g. `BodyText.mediumStyle(context)`, instead of bare `TextStyle`s
- Spacing, radius and size tokens from `lib/core/themes/app_dimens.dart`

Do not use `GestureDetector` or `BoxDecoration` directly in UI code.

## Known issues

Open bugs found during development are tracked in [docs/known-bugs.md](docs/known-bugs.md). Add new findings there.
