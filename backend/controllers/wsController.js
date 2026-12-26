import {
  enqueuePlayer,
  playCardInRoom,
  removePlayerFromQueue,
} from '../services/roomService.js';

export function handleSocketConnection(ws) {
  ws.on('message', (raw) => {
    let data;
    try {
      data = JSON.parse(raw);
    } catch {
      return;
    }

    if (data.type === 'join_queue') {
      const result = enqueuePlayer(ws, data.name);
      if (!result.matched) {
        ws.send(JSON.stringify({ type: 'queued', waiting: result.waiting }));
      }
      return;
    }

    if (data.type === 'play_card' && ws.roomId) {
      playCardInRoom(ws.roomId, ws.playerIndex, data.card);
    }
  });

  ws.on('close', () => {
    removePlayerFromQueue(ws);
  });
}
