#!/bin/bash
set -e

echo "==================================="
echo "🚀 Pulse Release Build System"
echo "==================================="

# Directories
PROJECT_DIR="$(pwd)"
DIST_DIR="$PROJECT_DIR/dist"
APP_DIR="$DIST_DIR/Pulse.app"

# Clean previous dist
rm -rf "$DIST_DIR"
mkdir -p "$DIST_DIR"

echo "Building release executable..."
swift build -c release -Xswiftc -O -Xswiftc -whole-module-optimization

echo "Creating App Bundle structure..."
mkdir -p "$APP_DIR/Contents/MacOS"
mkdir -p "$APP_DIR/Contents/Resources"

echo "Copying executable..."
cp ".build/release/Pulse" "$APP_DIR/Contents/MacOS/"

echo "Copying resources..."
if [ -d "Pulse/Resources" ]; then
    cp -R "Pulse/Resources/"* "$APP_DIR/Contents/Resources/" 2>/dev/null || true
fi

echo "Creating Info.plist..."
cat > "$APP_DIR/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>Pulse</string>
    <key>CFBundleIdentifier</key>
    <string>com.antigravity.Pulse</string>
    <key>CFBundleName</key>
    <string>Pulse</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
</dict>
</plist>
EOF

echo "Ad-hoc signing the App Bundle..."
codesign --force --deep --sign - "$APP_DIR"

echo "Verifying signature..."
codesign --verify --verbose "$APP_DIR"

echo "==================================="
echo "✅ Build, Packaging, and Signing Complete!"
echo "Artifact: $APP_DIR"
echo "==================================="
