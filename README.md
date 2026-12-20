# unturned-server

Unturned dedicated server in Docker. The image holds only SteamCMD; the free dedicated server
(Steam app 1110390) is downloaded anonymously into `/data/server` on first start and updated on each
start (`UPDATE=1`).

Uses UDP `PORT` (server list queries) and `PORT+1` (game traffic) - forward both.
A Steam game server login token (`GSLT`, created at steamcommunity.com/dev/managegameservers for app
304930) is required for the server to appear on the Internet list; without it the server is
"anonymous" and only reachable by direct connect.

| Env | Default |
|---|---|
| PORT | 27015 |
| SERVER_ID | server (folder under Servers/) |
| NAME / MAP / MAXPLAYERS / PERSPECTIVE / MODE | Unturned Server / PEI / 24 / Both / Normal |
| PVE / WELCOME | 0 / empty |
| GSLT | empty |
| UPDATE / VALIDATE / EXTRA_ARGS | 1 / 0 / empty |

`Servers/<SERVER_ID>/Server/Commands.dat` is rewritten from these at each start; lines under
`# your commands` are kept. Gameplay settings: `Servers/<SERVER_ID>/Config_NormalDifficulty.txt`.
