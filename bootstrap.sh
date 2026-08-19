#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")" && pwd)

usage() {
	cat <<'EOF'
Bring up Tailscale, Caddy plus the hello origin, Mosh, and a tmux session.

Usage:
  ./bootstrap.sh
  ./bootstrap.sh --dry-run
  ./bootstrap.sh --help

Examples:
  ./bootstrap.sh --dry-run
  ./bootstrap.sh
EOF
}

DRY=0
for arg in "$@"; do
	case "$arg" in
		--help | -h)
			usage
			exit 0
			;;
		--dry-run)
			DRY=1
			;;
		*)
			echo "unknown argument: $arg" >&2
			usage >&2
			exit 2
			;;
	esac
done

run() {
	if [ "$DRY" = 1 ]; then
		sh "$1" --dry-run
		return
	fi
	sh "$1"
}

run "$ROOT/scripts/tailscale.sh"
run "$ROOT/scripts/caddy.sh"
run "$ROOT/scripts/mosh.sh"
run "$ROOT/scripts/tmux.sh"
