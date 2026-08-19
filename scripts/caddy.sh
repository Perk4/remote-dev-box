#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)

usage() {
	cat <<'EOF'
Run the loopback hello server and put Caddy in front of it.

Usage:
  scripts/caddy.sh
  scripts/caddy.sh --dry-run
  scripts/caddy.sh --help

Examples:
  scripts/caddy.sh --dry-run
  scripts/caddy.sh
  curl -sS http://127.0.0.1:8088/
EOF
}

DRY=0
case "${1:-}" in
	--help | -h)
		usage
		exit 0
		;;
	--dry-run)
		DRY=1
		;;
	"") ;;
	*)
		echo "unknown argument: $1" >&2
		usage >&2
		exit 2
		;;
esac

if [ "$DRY" = 1 ]; then
	echo "python3 $ROOT/demo.py &"
	echo "caddy start --config $ROOT/Caddyfile --adapter caddyfile"
	exit 0
fi

listening() {
	python3 -c "import socket; socket.create_connection(('127.0.0.1', $1), 0.2).close()" >/dev/null 2>&1
}

if ! command -v python3 >/dev/null 2>&1; then
	echo "python3 is required for demo.py" >&2
	exit 1
fi

if ! command -v caddy >/dev/null 2>&1; then
	echo "install Caddy first: https://caddyserver.com/docs/install" >&2
	echo "or run: docker compose up -d" >&2
	exit 1
fi

if ! listening 8080; then
	python3 "$ROOT/demo.py" &
	n=0
	while [ "$n" -lt 50 ]; do
		listening 8080 && break
		n=$((n + 1))
		sleep 0.05
	done
	listening 8080
fi

if ! listening 8088; then
	caddy start --config "$ROOT/Caddyfile" --adapter caddyfile
fi

curl -sS http://127.0.0.1:8088/
echo
