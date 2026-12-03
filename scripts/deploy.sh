#!/usr/bin/env bash
# Deploy erikriggenbach.com to the shared droplet, following /srv/HOSTING.md.
# Usage: scripts/deploy.sh          # site files only
#        scripts/deploy.sh --caddy  # also push the Caddy config, validate, reload
set -euo pipefail

cd "$(dirname "$0")/.."
HOST=sites-droplet
PROJECT=erikriggenbach

ssh "$HOST" "mkdir -p /srv/$PROJECT/public /srv/$PROJECT/log"
rsync -av --delete public/ "$HOST:/srv/$PROJECT/public/"

if [[ "${1:-}" == "--caddy" ]]; then
  scp deploy/$PROJECT.caddy "$HOST:/etc/caddy/sites/$PROJECT.caddy"
  # Never reload unless validate passes.
  ssh "$HOST" "sudo caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile && sudo systemctl reload caddy"
fi

echo
echo "erikriggenbach.com: $(curl -sI https://erikriggenbach.com | head -1)"
chess_status=$(curl -sI https://stillinbook.com | head -1)
echo "stillinbook.com:    $chess_status"
if [[ "$chess_status" != *" 200"* ]]; then
  echo "!! stillinbook.com is not returning 200. If --caddy was used, move"
  echo "!! /etc/caddy/sites/$PROJECT.caddy out, validate, reload, and investigate." >&2
  exit 1
fi
