# Call Break Pro — Flutter App

Flutter client for **Call Break Pro** supporting both Portrait and Landscape gameplay, AI bots, live scoreboard, emotes, and WebSocket lobby connectivity.

## Run Locally

```powershell
cd flutter_app
flutter pub get
flutter run
```

## Build Release APK

```powershell
cd flutter_app
flutter pub get
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

## Folder Layout

- `lib/main.dart` — app entry point, orientation preferences, and theme.
- `lib/engine/game_engine.dart` — `CallBreakEngine` (`ChangeNotifier`) implementing bidding, bots, Call Break trick rules, and 5-round scoring.
- `lib/models/` — `PlayingCard` and `Player` data models.
- `lib/screens/` — `LobbyScreen` and `GameScreen`.
- `lib/services/ws_service.dart` — WebSocket client (`MultiplayerService`).
- `lib/widgets/` — `PlayingCardWidget` and `PlayerBadge`.
