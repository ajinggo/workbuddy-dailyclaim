#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
out="$PWD/build"
app="$out/DailyClaim.app"
mkdir -p "$app/Contents/MacOS"
cp Info.plist "$app/Contents/"
mkdir -p "$app/Contents/Resources"
cp DailyClaim.icns "$app/Contents/Resources/"
plutil -lint "$app/Contents/Info.plist"
for arch in arm64 x86_64; do
  xcrun swiftc -O -module-cache-path "$out/cache" -target "$arch-apple-macosx13.0" Sources/main.swift -o "$out/$arch"
done
bin="$app/Contents/MacOS/DailyClaim"
lipo -create "$out/arm64" "$out/x86_64" -output "$bin"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
"$bin" --test
pkgbuild --component "$app" --install-location /Applications --identifier io.github.ajinggo.DailyClaim.pkg --version 1.0.1 "$out/DailyClaim-1.0.1.pkg"
