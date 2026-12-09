#!/usr/bin/env bash
# Bly3D — bootstrap in una riga. Prerequisiti: docker + un PAT GitHub
# (read:packages). Il token e' l'unica cosa che il cliente deve avere.
#
#   export BLY3D_TOKEN=<PAT>
#   curl -fsSL -H "Authorization: Bearer $BLY3D_TOKEN" \
#     https://raw.githubusercontent.com/Bck-Solutions/bly3d-release/main/install.sh | bash
#
# L'installer vero (bly3dctl) arriva DALL'IMMAGINE STESSA che verra' eseguita:
# niente file da copiare, un solo artefatto distribuito (ghcr.io).
set -euo pipefail
IMAGE="${BLY3D_IMAGE:-ghcr.io/bck-solutions/bly3d:latest}"
: "${BLY3D_TOKEN:?imposta BLY3D_TOKEN=<PAT GitHub read:packages> e rilancia}"
command -v docker >/dev/null 2>&1 || {
  echo "Bly3D: manca Docker. Installa: https://docs.docker.com/engine/install/"; exit 1; }

# ghcr accetta QUALSIASI username: conta solo il token. Proviamo a dedurre il
# login dall'API (JSON con spazi: "login": "x"), ma se fallisce non e' fatale.
GHUSER=$(curl -fsSL -H "Authorization: Bearer $BLY3D_TOKEN" https://api.github.com/user 2>/dev/null \
  | grep -o '"login": *"[^"]*"' | head -1 | cut -d'"' -f4)
GHUSER="${GHUSER:-oauth2}"
echo "$BLY3D_TOKEN" | docker login ghcr.io -u "$GHUSER" --password-stdin >/dev/null

echo "Bly3D: scarico l'installer dall'immagine $IMAGE ..."
docker pull -q "$IMAGE"
docker run --rm -v "$PWD:/w" --entrypoint cp "$IMAGE" /opt/bly3d/bin/bly3dctl /w/bly3dctl
chmod +x bly3dctl
# con `curl | bash` lo stdin e' la pipe: riattacchiamo il terminale, altrimenti
# l'installer non puo' fare le domande guidate. Senza tty (CI) resta non interattivo.
if [ -t 0 ]; then exec ./bly3dctl install "$@" < /dev/tty
elif [ -e /dev/tty ]; then exec ./bly3dctl install "$@" < /dev/tty
else exec ./bly3dctl install "$@" --yes
fi
