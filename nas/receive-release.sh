#!/bin/sh
# Publishes a site release on the NAS (installed as /share/Web/gamefeel-studio/bin/receive-release.sh).
# Reads a tar of the site on stdin; the commit id comes as the argument or, for the restricted deploy key,
# as the SSH command. Sending a commit that is already on the NAS only switches back to it.
set -eu

ROOT=/share/Web/gamefeel-studio
COMMIT=${1:-${SSH_ORIGINAL_COMMAND:-}}

case "$COMMIT" in
  ''|*[!0-9a-f]*) echo "Expected a commit id, got '$COMMIT'." >&2; exit 2 ;;
esac
if [ ${#COMMIT} -lt 7 ] || [ ${#COMMIT} -gt 40 ]; then
  echo "Expected a commit id, got '$COMMIT'." >&2; exit 2
fi

RELEASE=$ROOT/releases/$COMMIT
if [ -e "$RELEASE" ]; then
  cat > /dev/null
else
  # Unpack beside the releases, then rename: nginx never sees a half-written release.
  TMP=$(mktemp -d "$ROOT/releases/.incoming.XXXXXX")
  trap 'rm -rf "$TMP"' EXIT
  tar -xf - -C "$TMP"
  if [ ! -f "$TMP/index.html" ]; then echo "The archive has no index.html." >&2; exit 3; fi
  chmod 755 "$TMP"
  mv "$TMP" "$RELEASE"
  trap - EXIT
fi

ln -sfn "releases/$COMMIT" "$ROOT/current"
echo "Live: releases/$COMMIT"
