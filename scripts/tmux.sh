#!/bin/sh
set -eu

SESSION=dev

usage() {
	cat <<'EOF'
Create a named tmux session if it is not already running.

Usage:
  scripts/tmux.sh
  scripts/tmux.sh --dry-run
  scripts/tmux.sh --help

Examples:
  scripts/tmux.sh --dry-run
  scripts/tmux.sh
  tmux ls
  tmux attach -t dev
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
	echo "tmux has-session -t $SESSION || tmux new-session -d -s $SESSION"
	exit 0
fi

if ! command -v tmux >/dev/null 2>&1; then
	if command -v apt-get >/dev/null 2>&1; then
		apt-get update
		apt-get install -y tmux
	else
		echo "install tmux first" >&2
		exit 1
	fi
fi

tmux has-session -t "$SESSION" 2>/dev/null || tmux new-session -d -s "$SESSION"
tmux ls
