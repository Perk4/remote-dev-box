# remote-dev-box

Leave the build on a Linux box that stays on. Reach that box from any of your machines.

This is Scott Tolinski's Syntax stack as four host tools, not a product. Episode: [Mosh, Caddy & Tailscale](https://www.youtube.com/watch?v=0lAUBeTBtYY).

## What each piece is for

**Tailscale** (`scripts/tailscale.sh`). Puts the box on your tailnet. Other devices reach it by MagicDNS name or `tailscale ip`. No inbound public ports.

**Caddy** (`Caddyfile`, `scripts/caddy.sh`). Reverse proxy in front of one local origin. Here that origin is `demo.py` on `127.0.0.1:8080`. Caddy listens on `8088`. `compose.yaml` is the same pair in containers.

**Mosh** (`scripts/mosh.sh`). Shell that survives a laptop sleep or a network change. Install Mosh on the box and on the client. UDP `60000-61000` must reach the box on the tailnet.

**tmux** (`scripts/tmux.sh`). Named session `dev` that keeps running after you disconnect. Mosh gets you onto the box. tmux is the workspace you attach to.

## On a Linux box

```sh
./bootstrap.sh --dry-run
./bootstrap.sh
```

`tailscale up` prints a login URL on first run. Caddy must already be on `PATH`, or use `docker compose up -d` instead of `scripts/caddy.sh`.

From another device on the same tailnet, `BOX` is the hostname in `tailscale status`:

```sh
mosh USER@BOX
tmux attach -t dev
```

## Verify

```sh
tailscale status
curl -sS http://127.0.0.1:8088/
mosh USER@BOX
tmux ls
```

From another tailnet device, curl the box hostname or Tailscale IP on port `8088`.

## What you can check without a real tailnet

```sh
./check.sh
```

That run covers `--help`, `--dry-run`, `demo.py` on loopback, Caddyfile validate when `caddy` or Docker exists, and `docker compose config` when Compose exists.

Needs a real machine: `tailscale up` and `tailscale status`, a Mosh client connecting over UDP, and a tmux session you attach to after disconnecting.
