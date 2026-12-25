const http = require("http");
const WebSocket = require("ws");
const { randomUUID } = require("crypto");

const PORT = process.env.PORT || 3000;
const MAX_ROOMS = 200;
const ROOM_CAPACITY = 200;

const rooms = Array.from({ length: MAX_ROOMS }, (_, i) => ({
  id: i + 1,
  name: `MANIMARSH CITY ${String(i + 1).padStart(3, "0")}`,
  players: new Set()
}));

const clients = new Map();

const server = http.createServer((req, res) => {
  res.setHeader("Content-Type", "application/json");
  res.setHeader("Access-Control-Allow-Origin", "*");

  if (req.url === "/") {
    return res.end(JSON.stringify({
      game: "MANIMARSH NEXT CITY",
      status: "online",
      servers: MAX_ROOMS,
      capacity_per_server: ROOM_CAPACITY,
      total_capacity: MAX_ROOMS * ROOM_CAPACITY,
      players: clients.size
    }));
  }

  if (req.url === "/rooms") {
    return res.end(JSON.stringify(rooms.map(room => ({
      id: room.id,
      name: room.name,
      players: room.players.size,
      capacity: ROOM_CAPACITY
    }))));
  }

  res.statusCode = 404;
  res.end(JSON.stringify({ error: "Not found" }));
});

const wss = new WebSocket.Server({ server });

function send(ws, data) {
  if (ws.readyState === WebSocket.OPEN) {
    ws.send(JSON.stringify(data));
  }
}

function roomList() {
  return {
    type: "room_list",
    rooms: rooms.map(room => ({
      id: room.id,
      name: room.name,
      players: room.players.size,
      capacity: ROOM_CAPACITY
    }))
  };
}

function broadcastRoom(room, data, except = null) {
  for (const ws of room.players) {
    if (ws !== except) send(ws, data);
  }
}

function leaveRoom(ws) {
  const client = clients.get(ws);
  if (!client || !client.room) return;

  const room = rooms[client.room - 1];
  if (room) {
    room.players.delete(ws);
    broadcastRoom(room, {
      type: "player_left",
      id: client.id
    });
  }

  client.room = null;
}

function joinRoom(ws, roomId) {
  const client = clients.get(ws);
  const room = rooms[Number(roomId) - 1];

  if (!client || !room) {
    return send(ws, { type: "error", message: "Invalid server" });
  }

  if (client.room === room.id) {
    return send(ws, {
      type: "room_joined",
      room: room.id,
      players: room.players.size,
      capacity: ROOM_CAPACITY
    });
  }

  if (room.players.size >= ROOM_CAPACITY) {
    return send(ws, { type: "error", message: "SERVER_FULL" });
  }

  leaveRoom(ws);
  client.room = room.id;
  room.players.add(ws);

  send(ws, {
    type: "room_joined",
    room: room.id,
    name: room.name,
    id: client.id,
    players: room.players.size,
    capacity: ROOM_CAPACITY
  });

  broadcastRoom(room, {
    type: "player_joined",
    id: client.id,
    name: client.name
  }, ws);

  broadcastRoom(room, roomList());
}

wss.on("connection", ws => {
  const client = {
    id: randomUUID(),
    name: "Player",
    room: null
  };

  clients.set(ws, client);

  send(ws, {
    type: "welcome",
    id: client.id,
    servers: MAX_ROOMS
  });

  ws.on("message", raw => {
    try {
      const msg = JSON.parse(raw.toString());

      if (msg.type === "list_rooms") {
        return send(ws, roomList());
      }

      if (msg.type === "join_room") {
        client.name = String(msg.name || "Player").slice(0, 20);
        return joinRoom(ws, msg.room);
      }

      if (msg.type === "leave_room") {
        leaveRoom(ws);
        return send(ws, { type: "left_room" });
      }

      // سازگاری اولیه با کلاینت قدیمی
      if (msg.type === "join") {
        client.name = String(msg.name || "Player").slice(0, 20);
        return joinRoom(ws, 1);
      }

      if (msg.type === "state" && client.room) {
        const room = rooms[client.room - 1];
        broadcastRoom(room, {
          type: "state",
          id: client.id,
          x: Number(msg.x) || 0,
          y: Number(msg.y) || 0,
          z: Number(msg.z) || 0,
          rotation: Number(msg.rotation) || 0
        }, ws);
      }
    } catch {
      send(ws, { type: "error", message: "Invalid message" });
    }
  });

  ws.on("close", () => {
    leaveRoom(ws);
    clients.delete(ws);
  });
});

server.listen(PORT, "0.0.0.0", () => {
  console.log("MANIMARSH NEXT CITY ONLINE");
  console.log("PORT:", PORT);
  console.log("ROOMS:", MAX_ROOMS);
  console.log("CAPACITY:", ROOM_CAPACITY);
});
