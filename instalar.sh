#!/bin/bash
# Firma la app ya compilada con tu cuenta de Apple, la instala en tu iPhone y la abre.
# Uso: EQUIPO=XXXXXXXXXX IPHONE=identificador APP_ID=com.tunombre.bisagra ./instalar.sh
#   EQUIPO  tu Team ID (Xcode > Settings > Accounts)
#   IPHONE  el identificador de tu iPhone (xcrun devicectl list devices)
#   APP_ID  un identificador propio; no lo cambies despues o se instalara como otra app
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")" && pwd)"
SALIDA="$RAIZ/build-ios"
: "${EQUIPO:?Falta EQUIPO (tu Team ID de Apple)}"
: "${IPHONE:?Falta IPHONE (xcrun devicectl list devices)}"
: "${APP_ID:?Falta APP_ID (por ejemplo com.tunombre.bisagra)}"

cmake -S "$RAIZ" -B "$SALIDA" -DAZAHAR_IOS_BUNDLE_ID="$APP_ID" > /dev/null
nice -n 10 cmake --build "$SALIDA" --config Release --target azahar_ios -- \
  -sdk iphoneos -quiet -jobs "${TAREAS:-4}" -allowProvisioningUpdates \
  CODE_SIGNING_ALLOWED=YES CODE_SIGNING_REQUIRED=YES CODE_SIGN_STYLE=Automatic \
  CODE_SIGN_IDENTITY="Apple Development" DEVELOPMENT_TEAM="$EQUIPO"

APP="$(find "$SALIDA" -name 'Neroli.app' -type d -path '*Release*' | head -1)"
[ -n "$APP" ] || { echo "No encuentro la app compilada"; exit 1; }
codesign --verify --deep --strict "$APP"
xcrun devicectl device install app --device "$IPHONE" "$APP"
xcrun devicectl device process launch --device "$IPHONE" "$APP_ID"
