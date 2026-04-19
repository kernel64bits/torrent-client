#!/bin/zsh
# Wrapper around docker compose.
# Reads the NordVPN access token from Keychain, fetches a WireGuard private key
# from the NordVPN API, and injects it into docker compose at runtime.
#
# Usage: ./run.sh [docker compose args]
#   e.g. ./run.sh up -d
#        ./run.sh down
#        ./run.sh logs -f

set -e

NORDVPN_TOKEN=$(security find-generic-password -s "torrent-client-nordvpn" -a "access-token" -w 2>/dev/null) || {
  echo "Error: NordVPN token not found in Keychain. Run ./keychain-setup.sh first."
  exit 1
}

echo "Fetching WireGuard private key from NordVPN..."

RESPONSE=$(curl -sf "https://api.nordvpn.com/v1/users/services/credentials" \
  -u "token:${NORDVPN_TOKEN}") || {
  echo "Error: Failed to reach NordVPN API. Check your token and internet connection."
  exit 1
}

WIREGUARD_PRIVATE_KEY=$(echo "$RESPONSE" | python3 -c \
  "import sys,json; print(json.load(sys.stdin)['nordlynx_private_key'])") || {
  echo "Error: Could not parse WireGuard private key from API response."
  exit 1
}

export WIREGUARD_PRIVATE_KEY

exec docker compose -f "$(dirname "$0")/docker-compose.yml" "$@"
