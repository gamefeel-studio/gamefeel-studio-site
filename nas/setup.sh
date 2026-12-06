#!/bin/sh
# Starts the GameFeel stack (docker-compose.yml beside this script). Run with sudo from an interactive SSH session.
# The first time, asks for the gamefeel-nas tunnel token and keeps it in .env (root only, not shown on screen).
# Replaces the hand-made containers of the same names, which ran on Achievers' network.
set -eu

DOCKER=/share/CACHEDEV1_DATA/.qpkg/container-station/bin/docker
cd "$(dirname "$0")"

if [ ! -s .env ]; then
  printf 'Token du tunnel gamefeel-nas (eyJ...), invisible a la saisie : '
  read -r -s TOKEN
  echo
  case "$TOKEN" in eyJ*) ;; *) echo "Ce n'est pas un token de tunnel." >&2; exit 1 ;; esac
  umask 077
  printf 'TUNNEL_TOKEN=%s\n' "$TOKEN" > .env
fi

$DOCKER compose config -q
for c in gamefeel-studio gamefeel-courses gamefeel-course-admin; do
  if PROJECT=$($DOCKER inspect -f '{{index .Config.Labels "com.docker.compose.project"}}' "$c" 2> /dev/null) \
     && [ "$PROJECT" != gamefeel ]; then
    $DOCKER rm -f "$c" > /dev/null && echo "Ancien conteneur $c retire."
  fi
done
# Left behind by the first attempt, when Container Station failed to create it.
$DOCKER network rm gamefeel_default > /dev/null 2>&1 || true
$DOCKER compose up -d
$DOCKER compose ps --format '{{.Name}} {{.Status}}'
