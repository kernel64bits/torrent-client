#!/bin/zsh
# One-time setup: store your NordVPN access token in macOS Keychain.
# Get it at: nordvpn.com → Account → Services → NordVPN → Access token

set -e

print -n "NordVPN access token: "
read -s NORDVPN_TOKEN
echo

security add-generic-password -s "torrent-client-nordvpn" -a "access-token" -w "$NORDVPN_TOKEN" -U

echo "Token stored in Keychain under 'torrent-client-nordvpn'."
