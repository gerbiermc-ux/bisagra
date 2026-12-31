#!/bin/bash
# Configura y compila la app para iPhone (sin firmar).
# Uso: ./compilar.sh [configurar|compilar|todo]     TAREAS=3 limita los procesos simultaneos.
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")" && pwd)"
SALIDA="$RAIZ/build-ios"
TAREAS="${TAREAS:-4}"
command -v cmake > /dev/null || { echo "Falta CMake: instalalo con 'brew install cmake'"; exit 1; }

configurar() {
  cmake -S "$RAIZ" -B "$SALIDA" -G Xcode \
    -DCMAKE_SYSTEM_NAME=iOS -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=16.0 \
    -DCMAKE_XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED=NO \
    -DCMAKE_XCODE_ATTRIBUTE_CODE_SIGNING_REQUIRED=NO \
    -DCMAKE_XCODE_ATTRIBUTE_CODE_SIGN_IDENTITY="" \
    -DENABLE_QT=OFF -DENABLE_SDL2=OFF -DENABLE_WEB_SERVICE=OFF -DENABLE_ROOM=OFF \
    -DENABLE_LTO=OFF -DAZAHAR_IOS_THIN_LTO=ON \
    -DCITRA_USE_PRECOMPILED_HEADERS=OFF -DCITRA_WARNINGS_AS_ERRORS=OFF \
    -DENABLE_IOS_APP=ON -DAZAHAR_IOS_ENTITLEMENTS=OFF -DAZAHAR_IOS_JIT_HELPER=OFF
}
compilar() {
  nice -n 10 cmake --build "$SALIDA" --config Release --target azahar_ios -- \
    -sdk iphoneos -quiet -jobs "$TAREAS" CODE_SIGNING_ALLOWED=NO
}
case "${1:-todo}" in
  configurar) configurar ;;
  compilar) compilar ;;
  todo) configurar; compilar ;;
  *) echo "Uso: $0 [configurar|compilar|todo]"; exit 1 ;;
esac
