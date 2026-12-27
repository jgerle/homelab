#!/usr/bin/env bash
set -euo pipefail

REPO="/home/salatmann/homelab"
STACKS=(pihole paperless teslamate vaultwarden)

echo "== SSH user & docker =="
id
docker compose version

echo "== Repo =="
test -w "$REPO" && echo "repo writable: $REPO"
git -C "$REPO" rev-parse --short HEAD

echo "== Compose stacks =="
for d in "${STACKS[@]}"; do
  f="/home/salatmann/$d/compose.yaml"
  echo "-- $d --"
  docker compose -f "$f" ps --status running | head -5
done

echo "== traefik (legacy filename) =="
docker compose -f /home/salatmann/traefik/docker-compose.yaml ps --status running | head -5

echo "OK"