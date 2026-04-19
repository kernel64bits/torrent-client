# torrent-client

qBittorrent routed through NordVPN via WireGuard. Kill switch enforced — if the VPN drops, all torrent traffic is cut.

## macOS

### Requirements

- [Docker Desktop for Mac](https://www.docker.com/products/docker-desktop/)
- A NordVPN account

### Setup

**1. Store your NordVPN access token in Keychain** (one-time)

Get your token at: nordvpn.com → Account → Services → NordVPN → Access token

```bash
./macos/keychain-setup.sh
```

**2. Start**

```bash
./macos/run.sh up -d
```

The WireGuard private key is fetched from the NordVPN API at startup — nothing sensitive touches disk.

### Usage

```bash
./macos/run.sh up -d        # start in background
./macos/run.sh down         # stop
./macos/run.sh logs -f      # follow logs
./macos/run.sh logs gluetun # VPN logs only
```

Web UI: **http://localhost:8080**. Downloads land in `~/Downloads/torrent`.

### Verify VPN

```bash
docker exec qbittorrent curl -s https://ipinfo.io
```

Should return a NordVPN server IP in the Netherlands, not your home IP.

---

## QNAP (Container Station)

### Requirements

- Container Station installed on QUTS Hero
- A NordVPN account

### Setup

**1. Get your WireGuard private key** (run on your Mac)

```bash
curl -sf "https://api.nordvpn.com/v1/users/services/credentials" \
  -u "token:$(security find-generic-password -s torrent-client-nordvpn -a access-token -w)" \
  | python3 -c "import sys,json; print(json.load(sys.stdin)['nordlynx_private_key'])"
```

**2. Paste the key into `qnap/docker-compose.yml`** — replace `paste_your_key_here` with the output above.

**3. Create the app in Container Station**

Applications → Create → paste the contents of `qnap/docker-compose.yml`.

**4. Upload the qBittorrent config** via File Station

- Stop the app in Container Station
- In File Station, navigate to `/share/Container/qbittorrent-config/qBittorrent/`
- Upload `qnap/qBittorrent.conf`, replacing the existing file
- Start the app

**5. Set a password**

Open `http://nas-ip:8081` → Tools → Options → Web UI → Authentication.

### Verify VPN

In Container Station, open a terminal in the qbittorrent container and run:

```bash
curl https://ipinfo.io
```

Should return a NordVPN server IP in the Netherlands, not your home IP.

---

## File structure

```
macos/
├── docker-compose.yml            # gluetun (VPN) + qbittorrent
├── run.sh                        # reads token from Keychain, starts docker compose
├── keychain-setup.sh             # one-time: stores NordVPN token in Keychain
└── config/qBittorrent/           # qBittorrent config (persisted)

qnap/
├── docker-compose.yml            # gluetun (VPN) + qbittorrent for Container Station
└── qBittorrent.conf              # template to upload via File Station on first setup
```
