# Call Break Pro Backend

Real-time WebSocket matchmaking and game-room server built with Node.js and `ws`.

## Run Locally

```powershell
cd backend
npm install
npm run dev
```

For production:

```powershell
npm start
```

Copy `.env.example` to `.env` if you want to override `PORT` (default `8080`).

## Folder Layout

- `config/env.js` — loads `.env` and exports typed environment variables.
- `controllers/wsController.js` — handles WebSocket connections and dispatches client events (`join_queue`, `play_card`).
- `services/deckService.js` — creates and shuffles a standard 52-card deck.
- `services/roomService.js` — manages the matchmaking queue, room creation, turn updates, and broadcasts.
- `server.js` — entry point that starts the `WebSocketServer`.
