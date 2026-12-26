import { WebSocketServer } from 'ws';
import { PORT } from './config/env.js';
import { handleSocketConnection } from './controllers/wsController.js';

const wss = new WebSocketServer({ port: PORT });

wss.on('connection', handleSocketConnection);

console.log(`Call Break Pro WebSocket server running on ws://localhost:${PORT}`);
