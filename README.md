# CITY LIFE RP

A browser-based multiplayer 3D roleplay game. Node.js + Socket.IO server, Three.js client, WebRTC voice.
All art is generated in code, so there are no third-party game assets.

## Run it (5 minutes)

Needs [Node.js](https://nodejs.org) 20 or newer.

    npm install
    npm start

Open http://localhost:3000, create an account and press **Play now**.
To try multiplayer alone, open a second window in a private/incognito tab and register a second account.

## Play with friends over the internet

Browsers only allow the microphone on **HTTPS** (or localhost), so friends need an https:// link.

**Quick session from your own PC.** Keep `npm start` running, install
[cloudflared](https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/downloads/), then:

    cloudflared tunnel --url http://localhost:3000

Send friends the https://….trycloudflare.com address. It lasts while both programs run.

**Permanent hosting** (Render, Railway, Fly.io, a VPS, etc.). Push this folder to a Git repository and create a web service:

| Setting | Value |
|---|---|
| Build command | `npm ci --omit=dev` |
| Start command | `npm start` |
| Health check | `/health` |
| `DATABASE_URL` | PostgreSQL connection string (Supabase works) |
| `SESSION_SECRET` | a long random string |
| `TRUST_PROXY` | `1` (the host's proxy supplies the visitor's IP) |

A `Dockerfile` and a `docker-compose.yml` (game + PostgreSQL) are included. With Docker:

    SESSION_SECRET=$(openssl rand -hex 32) DB_PASSWORD=$(openssl rand -hex 16) docker compose up -d

Keep those two values: reuse them on every restart. Put an HTTPS proxy (Caddy, nginx) in front for a public domain.

Run **one** server instance. Rooms live in that process's memory.

## Database

Without `DATABASE_URL`, accounts are saved to `data/users.json`: fine at home, lost on hosts with temporary disks.
With it, the `users` table is created automatically. If Supabase reports a certificate error, set `PGSSL_NO_VERIFY=1`
(the connection stays encrypted but the certificate is not checked). Use Supabase's session pooler string if the
direct one does not connect from your host.

## Voice: add a TURN server

Voice goes directly between players. A public STUN server is preset, which is enough for many home networks.
Some mobile and office networks block direct links; those players need a TURN relay
([coturn](https://github.com/coturn/coturn) or a hosted service). The secrets stay on the server.

    TURN_URLS=turn:turn.example.com:3478
    TURN_SECRET=...                      # coturn "use-auth-secret" (recommended)
    # or: TURN_USERNAME=... TURN_PASSWORD=...   (these are sent to logged-in players)

## Settings (environment variables)

`PORT` (3000), `DATABASE_URL`, `DATA_DIR`, `SESSION_SECRET`, `TRUST_PROXY`, `STUN_URLS`, `TURN_*`,
`AUTH_PER_MINUTE` (20), `RECONNECT_GRACE_MS` (30000).

## Controls

WASD move · mouse look (click the game) · Shift sprint · Space jump / handbrake · C crouch ·
E car or shop · left click fire · right click aim · R reload · 1–6 / wheel weapons · F job action ·
G emotes · H handshake · Q nearest player · T chat · M map · I inventory · V push-to-talk · N mute · Tab menu

## How to do things

- **Invite a friend:** share the room code (top left), or add them under Friends and press *To my room*.
- **Missions together:** make a group, have everyone join the same room, and the leader presses *Start* under Missions.
- **Guns:** buy at the Gun Shop in the city. PvP rooms give a free loadout.
- **Vehicles:** public ones are parked around town. Bought ones are brought out at Garage & Motors.
- **Voice:** press *Enable voice*. You hear players within 35 m, your group anywhere, and friends you call.

## Code map

    shared/world.js    city layout, weapons, vehicles, physics (server and browser use the same code)
    server/index.js    accounts, rooms, commands, sockets
    server/room.js     authoritative simulation, combat, vehicles
    server/missions.js social.js economy.js store.js
    public/js/         main.js (net, input, prediction), scene.js (3D), ui.js, voice.js

## Tests

    npm test                                                     # server integration tests
    TEST_DATABASE_URL=postgres://… npm test                      # same, on PostgreSQL (use a throwaway database)
    python3 test/browser.test.py http://localhost:3000 shots/    # two real browsers (needs Python Playwright)

The browser test creates accounts, so point it at a development server.

## Anti-cheat and its limits

The server decides movement, speed, vehicle entry, ammunition, fire rate, hits, damage, money, shop range and
mission progress. Clients send only key states and aim angles. Aimbots and see-through-wall mods are **not**
detected: nearby players' positions have to be sent to the client to draw them.

## Not built yet

- Buildings cannot be entered. Shops and the apartment are menus at the door; an apartment is a spawn point.
- Blocky characters and cars, simple animations; the only sound effect is gunfire.
- Random matching is text chat (add each other as friends to voice call). Trading covers money, medkits and repair kits.
- No touch or gamepad controls, password reset, admin/ban tools or profanity filter. Players can mute each other.
- One server process. Going beyond that means splitting rooms across servers and using a voice SFU.
