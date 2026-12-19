#!/bin/bash
# CS2InMac.app ni yig'adi: SwiftUI oyna + ichida ../cs2inmac skripti (skript o'zgarsa qayta yig').
set -euo pipefail
cd "$(dirname "$0")"

VERSION="0.1.0"
APP="build/CS2InMac.app"
rm -rf build
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
# -target: aks holda minimal macOS = build qilingan Mac'ning versiyasi bo'lib qoladi.
swiftc -O -parse-as-library -target arm64-apple-macos14.0 CS2InMac.swift -o "$APP/Contents/MacOS/CS2InMac"
cp ../cs2inmac "$APP/Contents/Resources/"
cat >"$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key><string>CS2InMac</string>
  <key>CFBundleIdentifier</key><string>io.github.qobulovasror.cs2-in-mac</string>
  <key>CFBundleName</key><string>CS2InMac</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>$VERSION</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
EOF
# Butun paket imzolanadi (ad-hoc), aks holda yuklab olingan nusxani macOS "shikastlangan" deydi.
codesign --force --sign - "$APP"
ditto -c -k --keepParent "$APP" "build/CS2InMac-$VERSION.zip"
echo "Tayyor: $PWD/$APP va build/CS2InMac-$VERSION.zip"
