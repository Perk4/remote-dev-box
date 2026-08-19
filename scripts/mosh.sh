#!/bin/sh
set -eu

usage() {
	cat <<'EOF'
Install Mosh if missing. UDP 60000-61000 must reach this box.

Usage:
  scripts/mosh.sh
  scripts/mosh.sh --dry-run
  scripts/mosh.sh --help

Examples:
  scripts/mosh.sh --dry-run
  sudo scripts/mosh.sh
  mosh USER@$(tailscale ip -4)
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
	echo 'command -v mosh-server || { apt-get update && apt-get install -y mosh; }'
	exit 0
fi

if command -v mosh-server >/dev/null 2>&1; then
	echo "mosh-server ok"
	exit 0
fi

if command -v apt-get >/dev/null 2>&1; then
	apt-get update
	apt-get install -y mosh
	exit 0
fi

echo "install Mosh: https://mosh.org/#getting" >&2
exit 1
