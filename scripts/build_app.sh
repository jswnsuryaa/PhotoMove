#!/bin/zsh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "Building PhotoMove…"
swift build -c release --product PhotoMove
BIN_PATH="$(swift build -c release --show-bin-path)"

APP="$ROOT/dist/PhotoMove.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

cp "$BIN_PATH/PhotoMove" "$APP/Contents/MacOS/PhotoMove"
cp "$ROOT/Resources/Info.plist" "$APP/Contents/Info.plist"

if [[ ! -f "$ROOT/Resources/AppIcon.icns" ]]; then
    echo "Membuat ikon aplikasi…"
    ICONSET="$ROOT/.build/PhotoMove.iconset"
    rm -rf "$ICONSET"
    mkdir -p "$ICONSET"
    swift "$ROOT/scripts/make_icon.swift" "$ROOT/.build/photomove-icon.png"
    for size in 16 32 128 256 512; do
        sips -z "$size" "$size" "$ROOT/.build/photomove-icon.png" --out "$ICONSET/icon_${size}x${size}.png" >/dev/null
        double=$((size * 2))
        sips -z "$double" "$double" "$ROOT/.build/photomove-icon.png" --out "$ICONSET/icon_${size}x${size}@2x.png" >/dev/null
    done
    iconutil -c icns "$ICONSET" -o "$ROOT/Resources/AppIcon.icns"
fi

cp "$ROOT/Resources/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"

codesign --force --deep --sign - "$APP" >/dev/null 2>&1 || true
touch "$APP"

echo
echo "Selesai: $APP"
echo "Buka dengan: open \"$APP\""
