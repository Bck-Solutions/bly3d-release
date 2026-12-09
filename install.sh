#!/usr/bin/env bash
# Bly3D — bootstrap in una riga. L'unica cosa che serve e' il token GitHub.
# Docker NON e' richiesto: con docker bly3dctl usa l'immagine, senza installa
# il runtime nativo dal Release.
#
#   export BLY3D_TOKEN=<PAT GitHub read:packages>
#   curl -fsSL -H "Authorization: Bearer $BLY3D_TOKEN" \
#     https://raw.githubusercontent.com/Bck-Solutions/bly3d-release/main/install.sh | bash
set -euo pipefail
REPO="${BLY3D_REPO:-Bck-Solutions/bly3d-release}"
: "${BLY3D_TOKEN:?imposta BLY3D_TOKEN=<PAT GitHub read:packages> e rilancia}"

case "$(uname -s)/$(uname -m)" in
  Linux/x86_64)              ASSET=bly3dctl-linux-x64 ;;
  Darwin/arm64)              ASSET=bly3dctl-darwin-arm64 ;;
  MINGW*|MSYS*|CYGWIN*)      ASSET=bly3dctl-windows-x64.exe ;;
  *) echo "Bly3D: piattaforma non supportata: $(uname -s)/$(uname -m)"; exit 1 ;;
esac

# Il download di un asset di un release PRIVATO non accetta il Bearer
# sull'URL github.com (404 anche col token giusto, misurato): si passa
# dall'API con Accept: application/octet-stream (verificato 200).
API="https://api.github.com/repos/$REPO"
AID=$(curl -fsSL -H "Authorization: Bearer $BLY3D_TOKEN" "$API/releases/latest" \
  | tr ',' '\n' | grep -B1 "\"name\": \"$ASSET\"" | grep -o 'assets/[0-9]*' | head -1 | cut -d/ -f2)
[ -n "$AID" ] || { echo "Bly3D: asset $ASSET non trovato nei release di $REPO"; exit 1; }

echo "Bly3D: scarico $ASSET dal release ..."
curl -fsSL -H "Authorization: Bearer $BLY3D_TOKEN" -H "Accept: application/octet-stream" \
  "$API/releases/assets/$AID" -o bly3dctl
chmod +x bly3dctl
# con `curl | bash` lo stdin e' la pipe: riattacchiamo il terminale, altrimenti
# l'installer non puo' fare le domande guidate.
if [ -e /dev/tty ]; then exec ./bly3dctl install "$@" < /dev/tty
else exec ./bly3dctl install "$@" --yes
fi
