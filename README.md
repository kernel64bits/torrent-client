# torrent-client

Dockerized torrent client (qBittorrent) routed through NordVPN via WireGuard. All torrent traffic goes through the VPN — if the VPN drops, the kill switch cuts internet access entirely.

## Features

- **qBittorrent** with a web UI accessible at `http://localhost:8080`
- **NordVPN via WireGuard** (faster than OpenVPN)
- **Kill switch** — torrent container has no direct internet access, only through the VPN gateway
- **macOS Keychain** — credentials are never stored on disk or committed
- **ARM64 compatible** — works on Apple Silicon (M1/M2/M3/M4/M5)

## Requirements

- [Docker Desktop for Mac](https://www.docker.com/products/docker-desktop/)
- A NordVPN account

## Setup

**1. Store your NordVPN access token in Keychain**

Get your token at: nordvpn.com → Account → Services → NordVPN → Access token

```bash
./keychain-setup.sh
```

**2. Start**

```bash
./run.sh up -d
```

The WireGuard private key is fetched from the NordVPN API at startup — nothing sensitive touches disk.

## Usage

```bash
./run.sh up -d        # start in background
./run.sh down         # stop
./run.sh logs -f      # follow logs (both containers)
./run.sh logs gluetun # VPN logs only
```

Open the web UI at **http://localhost:8080**. Downloads land in `./downloads/`.

## Verify the VPN

Check the IP seen by the torrent container:

```bash
docker exec qbittorrent curl -s https://ipinfo.io
```

It should return a NordVPN server IP, not your home IP.

**Test the kill switch:**

```bash
./run.sh stop gluetun
docker exec qbittorrent curl -s --max-time 5 https://ipinfo.io  # should fail
./run.sh start gluetun
```

## File structure

```
.
├── docker-compose.yml               # gluetun (VPN) + qbittorrent
├── run.sh                           # wrapper: reads token from Keychain, runs docker compose
├── keychain-setup.sh                # one-time: stores NordVPN token in Keychain
├── .env.example                     # documents what credentials are needed
├── config/qBittorrent/              # qBittorrent config (persisted, gitignored except qBittorrent.conf)
└── downloads/                       # downloaded files (gitignored)
```
