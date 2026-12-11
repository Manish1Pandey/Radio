#!/bin/sh
# Runs the whole backend on this Mac for testing: LiveKit and the Serverpod server.
# Phones on the same Wi-Fi reach it at http://<this Mac's IP>:8080.
set -e
cd "$(dirname "$0")/radio_server_server"
PASS=config/passwords.yaml
IP=$(ipconfig getifaddr en0 || ipconfig getifaddr en1)
[ -n "$IP" ] || { echo "Join a Wi-Fi network first."; exit 1; }

# One-time: random LiveKit keys and an admin key, kept in the ignored passwords file.
if ! grep -q livekitKey "$PASS"; then
  rand() { LC_ALL=C tr -dc 'A-Za-z0-9' </dev/urandom | head -c "$1"; }
  python3 - "$PASS" "API$(rand 12)" "$(rand 40)" "$(rand 24)" <<'PY'
import re, sys
path, key, secret, admin = sys.argv[1:]
text = open(path).read()
add = f"""  livekitKey: '{key}'
  livekitSecret: '{secret}'
  livekitApiUrl: 'http://localhost:7880'
  livekitPublicUrl: 'ws://localhost:7880'
  adminKey: '{admin}'
"""
text = re.sub(r"(development:\n)", r"\1" + add, text, count=1)
open(path, "w").write(text)
PY
fi

KEY=$(sed -n "s/.*livekitKey: '\(.*\)'/\1/p" "$PASS" | head -1)
SECRET=$(sed -n "s/.*livekitSecret: '\(.*\)'/\1/p" "$PASS" | head -1)
# Phones must reach LiveKit by this Mac's current address.
sed -i '' "s#livekitPublicUrl: .*#livekitPublicUrl: 'ws://$IP:7880'#" "$PASS"

livekit-server --bind 0.0.0.0 --node-ip "$IP" --keys "$KEY: $SECRET" >/tmp/radio-livekit.log 2>&1 &
LK=$!
trap 'kill $LK 2>/dev/null' EXIT INT TERM
echo "LiveKit  ws://$IP:7880"
echo "Server   http://$IP:8080"
dart bin/main.dart --apply-migrations
