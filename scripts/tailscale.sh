#!/bin/sh
set -eu

usage() {
	cat <<'EOF'
Install Tailscale if missing, then join the tailnet.

Usage:
  scripts/tailscale.sh
  scripts/tailscale.sh --dry-run
  scripts/tailscale.sh --help

Examples:
  scripts/tailscale.sh --dry-run
  sudo scripts/tailscale.sh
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
	echo 'command -v tailscale || curl -fsSL https://tailscale.com/install.sh | sh'
	echo 'tailscale up'
	exit 0
fi

if ! command -v tailscale >/dev/null 2>&1; then
	# Official installer: https://tailscale.com/kb/1031/install-linux
	curl -fsSL https://tailscale.com/install.sh | sh
fi

tailscale up
tailscale status
