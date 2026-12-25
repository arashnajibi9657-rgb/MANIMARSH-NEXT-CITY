const WebSocket = require("ws");
const http = require("http");
const crypto = require("crypto");

const PORT = process.env.PORT || 3000;
const server = http.createServer((req, res) => {
  res.writeHead(200, {"Content-Type":"application/json"});
  res.end(JSON.stringify({
    game:"MANIMARSH NEXT CITY ONLINE",
    status:"online",
    players:clients.size
  }));
});

const wss = new WebSocket.Server({server});
const clients = new Map();

function send(ws, data) {
  if (ws.readyState === WebSocket.OPEN)
    ws.send(JSON.stringify(data));
}

function broadcast(data, except=null) {
  for (const ws of wss.clients) {
    if (ws !== except) send(ws, data);
  }
}

wss.on("connection", ws => {
  const id = crypto.randomUUID();
  const player = {
    id,
    name:"Player",
    x:0,
    y:2,
    z:0,
    rotation:0
  };

  clients.set(ws, player);

  send(ws, {
    type:"welcome",
    id,
    players:[...clients.values()].filter(p=>p.id!==id)
  });

  ws.on("message", raw => {
    try {
      const msg = JSON.parse(raw.toString());

      if (msg.type === "join") {
        player.name = String(msg.name || "Player").slice(0,20);
        broadcast({type:"player_joined",player},ws);
      }

      if (msg.type === "state") {
        for (const key of ["x","y","z","rotation"]) {
          const value = Number(msg[key]);
          if (Number.isFinite(value)) player[key] = value;
        }

        broadcast({type:"state",player},ws);
      }
    } catch {}
  });

  ws.on("close", () => {
    clients.delete(ws);
    broadcast({type:"player_left",id});
  });
});

server.listen(PORT,"0.0.0.0",()=>{
  console.log("MANIMARSH ONLINE SERVER");
  console.log("PORT:",PORT);
});
