# Call Break Pro

Full-stack **Call Break** card game with a Flutter mobile client and a modular Node.js WebSocket multiplayer server.

## Project Layout

```text
call_break_pro/
├── .editorconfig                 # Shared formatting rules (2-space indent, UTF-8, LF)
├── .gitignore                    # Root ignore rules
├── .github/workflows/
│   └── build_apk.yml             # GitHub Actions release APK builder
├── backend/                      # Node.js WebSocket multiplayer server
│   ├── config/                   # Environment & server configuration
│   ├── controllers/              # WebSocket message & connection handlers
│   ├── services/                 # Deck, matchmaking queue, and room state
│   ├── .env.example              # Environment variable template
│   ├── .gitignore                # Backend-specific ignore rules
│   ├── package.json              # Scripts & dependencies (ESM)
│   ├── README.md                 # Backend setup & protocol docs
│   └── server.js                 # Server entry point
└── flutter_app/                  # Flutter client (Android, Portrait & Landscape)
    ├── android/                  # Android Gradle scaffolding
    ├── lib/
    │   ├── engine/               # CallBreakEngine (rules, bots, scoring)
    │   ├── models/               # PlayingCard & Player models
    │   ├── screens/              # LobbyScreen & GameScreen
    │   ├── services/             # WebSocket multiplayer client
    │   ├── widgets/              # PlayingCardWidget & PlayerBadge
    │   └── main.dart             # App entry point
    ├── analysis_options.yaml     # Dart linter rules
    ├── pubspec.yaml              # Flutter dependencies
    └── README.md                 # Flutter client setup & build docs
```

## Quick Start

### 1. Multiplayer Backend

```powershell
cd backend
npm install
npm run dev
```

### 2. Flutter App

```powershell
cd flutter_app
flutter pub get
flutter run
```

### 3. Build Release APK

```powershell
cd flutter_app
flutter pub get
flutter build apk --release
```

Output: `flutter_app/build/app/outputs/flutter-apk/app-release.apk`
# CallBreak
