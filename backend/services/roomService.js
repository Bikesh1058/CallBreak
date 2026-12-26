import { WebSocket } from 'ws';
import { createShuffledDeck } from './deckService.js';

const waitingQueue = [];
const rooms = new Map();

export function broadcastToRoom(room, payload) {
  const message = JSON.stringify(payload);
  room.players.forEach((player) => {
    if (player.ws.readyState === WebSocket.OPEN) {
      player.ws.send(message);
    }
  });
}

export function startRoom(players) {
  const roomId = `CB-${Math.random().toString(36).substring(2, 7).toUpperCase()}`;
  const deck = createShuffledDeck();

  const room = {
    roomId,
    players: players.map((player, index) => ({
      index,
      name: player.name,
      ws: player.ws,
      hand: deck.slice(index * 13, (index + 1) * 13),
      bid: 0,
      tricks: 0,
    })),
    trick: [],
    turn: 0,
  };

  rooms.set(roomId, room);

  room.players.forEach((player) => {
    player.ws.roomId = roomId;
    player.ws.playerIndex = player.index;
    player.ws.send(
      JSON.stringify({
        type: 'room_joined',
        roomId,
        playerIndex: player.index,
        hand: player.hand,
        players: room.players.map((pl) => ({ index: pl.index, name: pl.name })),
      })
    );
  });

  console.log(`Started room ${roomId}`);
  return room;
}

export function enqueuePlayer(ws, name) {
  waitingQueue.push({ ws, name: name || 'Player' });

  if (waitingQueue.length >= 4) {
    startRoom(waitingQueue.splice(0, 4));
    return { matched: true };
  }

  return { matched: false, waiting: waitingQueue.length };
}

export function removePlayerFromQueue(ws) {
  const idx = waitingQueue.findIndex((player) => player.ws === ws);
  if (idx !== -1) {
    waitingQueue.splice(idx, 1);
  }
}

export function playCardInRoom(roomId, playerIndex, card) {
  const room = rooms.get(roomId);
  if (!room || room.turn !== playerIndex) {
    return false;
  }

  room.trick.push({ playerIndex, card });
  room.turn = (room.turn + 1) % 4;

  broadcastToRoom(room, {
    type: 'card_played',
    playerIndex,
    card,
    nextTurn: room.turn,
  });

  return true;
}
