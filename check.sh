#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cd "$ROOT"

./bootstrap.sh --help >/dev/null
./bootstrap.sh --dry-run
scripts/tailscale.sh --help >/dev/null
scripts/caddy.sh --help >/dev/null
scripts/mosh.sh --help >/dev/null
scripts/tmux.sh --help >/dev/null

python3 -m py_compile demo.py

python3 demo.py &
demo_pid=$!
cleanup() {
	kill "$demo_pid" 2>/dev/null || true
}
trap cleanup EXIT

n=0
while [ "$n" -lt 50 ]; do
	if python3 -c "import socket; socket.create_connection(('127.0.0.1', 8080), 0.2).close()" >/dev/null 2>&1; then
		break
	fi
	n=$((n + 1))
	sleep 0.05
done

body=$(curl -sS http://127.0.0.1:8080/)
expected=$(printf 'hello\n')
[ "$body" = "$expected" ]

scripts/tmux.sh
tmux ls | grep -q '^dev:'

if command -v caddy >/dev/null 2>&1; then
	caddy validate --config Caddyfile --adapter caddyfile
elif command -v docker >/dev/null 2>&1; then
	docker run --rm -v "$ROOT/Caddyfile:/etc/caddy/Caddyfile:ro" caddy:2-alpine \
		caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile
else
	echo "skip Caddyfile validate (no caddy, no docker)"
fi

if docker compose version >/dev/null 2>&1; then
	docker compose config >/dev/null
else
	echo "skip compose config (no docker compose)"
fi

echo ok
