#!/usr/bin/env bash
# Bly3D — bootstrap in una riga. Canale PUBBLICO: il cancello e' la licenza,
# non il download. "Non pronto" si gestisce marcando il release pre-release
# (install.sh legge solo /latest).
#
#   curl -fsSL https://raw.githubusercontent.com/Bck-Solutions/bly3d-release/main/install.sh | bash
set -euo pipefail
REPO="${BLY3D_REPO:-Bck-Solutions/bly3d-release}"

case "$(uname -s)/$(uname -m)" in
  Linux/x86_64)         ASSET=bly3dctl-linux-x64 ;;
  Darwin/arm64)         ASSET=bly3dctl-darwin-arm64 ;;
  MINGW*|MSYS*|CYGWIN*) ASSET=bly3dctl-windows-x64.exe ;;
  *) echo "Bly3D: piattaforma non supportata: $(uname -s)/$(uname -m)"; exit 1 ;;
esac

echo "Bly3D: scarico $ASSET dal release ..."
curl -fsSL "https://github.com/$REPO/releases/latest/download/$ASSET" -o bly3dctl
chmod +x bly3dctl
# con `curl | bash` lo stdin e' la pipe: riattacchiamo il terminale per le
# domande guidate.
if [ -e /dev/tty ]; then exec ./bly3dctl install "$@" < /dev/tty
else exec ./bly3dctl install "$@" --yes
fi
