const express = require('express');
const cors = require('cors');
const jwt = require('jsonwebtoken');
const { v4: uuidv4 } = require('uuid');
const http = require('http');
const WebSocket = require('ws');
require('dotenv').config();

const app = express();
app.use(cors());
app.use(express.json());

const PORT = process.env.PORT || 3000;
const APP_ACCESS_KEY = process.env.HMS_ACCESS_KEY;
const APP_SECRET = process.env.HMS_SECRET;

// In-memory data store for the assignment
// This provides a "live" layer and simulates DB
const store = {
  users: [
    { id: 'u_dk', role: 'member', name: 'DK', email: 'dk@example.com', assignedTrainerId: 'u_aarav' },
    { id: 'u_aarav', role: 'trainer', name: 'Aarav (Lead Trainer)', email: 'aarav@example.com' }
  ],
  messages: [],
  callRequests: [],
  sessionLogs: [],
  rooms: {}
};

// 100ms Token Generation
app.get('/token', (req, res) => {
  const { userId, role, roomId } = req.query;

  if (!userId || !role || !roomId) {
    return res.status(400).json({ error: 'userId, role, and roomId are required' });
  }

  try {
    const payload = {
      access_key: APP_ACCESS_KEY,
      room_id: roomId,
      user_id: userId,
      role: role,
      type: 'app',
      version: 2,
      iat: Math.floor(Date.now() / 1000),
      nbf: Math.floor(Date.now() / 1000)
    };

    const token = jwt.sign(
      payload,
      APP_SECRET,
      {
        algorithm: 'HS256',
        expiresIn: '24h',
        jwtid: uuidv4()
      }
    );

    res.json({ token });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Failed to generate token' });
  }
});

// Create an HTTP server and pass it to WS
const server = http.createServer(app);
const wss = new WebSocket.Server({ server });

// Simple publish-subscribe via WebSocket
wss.on('connection', (ws) => {
  console.log('Client connected');

  ws.on('message', (message) => {
    try {
      const data = JSON.parse(message);
      console.log('Received:', data.type);
      
      // Store logic based on event type
      if (data.type === 'send_message') {
        const msg = data.payload;
        store.messages.push(msg);
        broadcast({ type: 'new_message', payload: msg });
      } else if (data.type === 'typing') {
        broadcast(data); // e.g. {type: 'typing', payload: {userId, chatId}}
      } else if (data.type === 'read_message') {
        const idx = store.messages.findIndex(m => m.id === data.payload.id);
        if (idx !== -1) {
            store.messages[idx].status = 'read';
            broadcast({ type: 'message_read', payload: store.messages[idx] });
        }
      } else if (data.type === 'create_call_request') {
        store.callRequests.push(data.payload);
        broadcast({ type: 'call_request_updated', payload: data.payload });
      } else if (data.type === 'update_call_request') {
        const idx = store.callRequests.findIndex(r => r.id === data.payload.id);
        if (idx !== -1) {
          store.callRequests[idx] = { ...store.callRequests[idx], ...data.payload };
          broadcast({ type: 'call_request_updated', payload: store.callRequests[idx] });
        }
      } else if (data.type === 'create_room_meta') {
        store.rooms[data.payload.id] = data.payload;
        broadcast({ type: 'room_meta_created', payload: data.payload });
      } else if (data.type === 'save_session_log') {
        store.sessionLogs.push(data.payload);
        broadcast({ type: 'session_log_created', payload: data.payload });
      } else if (data.type === 'sync_request') {
        // Send current state
        ws.send(JSON.stringify({
          type: 'sync_response',
          payload: {
            messages: store.messages,
            callRequests: store.callRequests,
            sessionLogs: store.sessionLogs,
            rooms: store.rooms
          }
        }));
      }

    } catch (e) {
      console.error('Failed to parse message', e);
    }
  });

  ws.on('close', () => {
    console.log('Client disconnected');
  });
});

function broadcast(data) {
  wss.clients.forEach(client => {
    if (client.readyState === WebSocket.OPEN) {
      client.send(JSON.stringify(data));
    }
  });
}

server.listen(PORT, () => {
  console.log(`Server listening on port ${PORT}`);
});
