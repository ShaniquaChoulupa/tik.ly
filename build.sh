#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
OUT="$ROOT/package"
# If Theos is installed, compile both iOS 10 CPU architectures and obtain its packaged dylib.
if [ -n "${THEOS:-}" ] && [ -d "$THEOS" ]; then
  (cd "$ROOT" && make package ARCHS="armv7 arm64")
fi
rm -rf "$OUT"
mkdir -p "$OUT/DEBIAN" "$OUT/Library/MobileSubstrate/DynamicLibraries"
cp "$ROOT/control" "$OUT/DEBIAN/control"
# Theos' universal build output is the compiled redirect; absent it, this is layout-only.
DYLIB=$(find "$ROOT/.theos" -name LegacyRedirect.dylib -type f 2>/dev/null | head -n 1 || true)
if [ -n "$DYLIB" ]; then
  cp "$DYLIB" "$OUT/Library/MobileSubstrate/DynamicLibraries/LegacyRedirect.dylib"
else
  echo 'No compiled dylib found; packaging layout only, redirect inactive.'
fi
cp "$ROOT/redirect-map.plist" "$OUT/Library/MobileSubstrate/DynamicLibraries/LegacyRedirect.plist"
dpkg-deb --build "$OUT" "$ROOT/LegacyRedirect.deb"