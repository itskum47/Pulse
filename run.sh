#!/bin/bash
set -e

echo "🔨 Building Pulse..."
swift build

echo "📦 Bundling Pulse.app..."
mkdir -p Pulse.app/Contents/MacOS
cp .build/arm64-apple-macosx/debug/Pulse Pulse.app/Contents/MacOS/Pulse

cat << 'EOF' > Pulse.app/Contents/Info.plist
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>Pulse</string>
    <key>CFBundleIdentifier</key>
    <string>com.pulse.app</string>
    <key>CFBundleName</key>
    <string>Pulse</string>
    <key>CFBundleVersion</key>
    <string>1.0</string>
    <key>LSUIElement</key>
    <true/>
</dict>
</plist>
EOF

# Kill if already running
pkill Pulse || true

echo "🚀 Launching Pulse!"
open Pulse.app
