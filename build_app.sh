#!/bin/bash
set -e

APP_NAME="Pulse"
BUILD_DIR=".build/release"
APP_DIR="$BUILD_DIR/$APP_NAME.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

echo "Building release executable..."
swift build -c release

echo "Creating App Bundle structure at $APP_DIR..."
mkdir -p "$MACOS_DIR"
mkdir -p "$RESOURCES_DIR"

echo "Copying executable..."
cp ".build/release/Pulse" "$MACOS_DIR/"

echo "Copying resources..."
# Copy SPM resources if any
if [ -d ".build/release/Pulse_Pulse.bundle" ]; then
    cp -R ".build/release/Pulse_Pulse.bundle" "$RESOURCES_DIR/"
fi

echo "Creating Info.plist..."
cat > "$CONTENTS_DIR/Info.plist" <<EOF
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
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
</dict>
</plist>
EOF

echo "Ad-hoc signing the App Bundle with entitlements..."
codesign --force --deep --options runtime --entitlements "Pulse/Pulse.entitlements" -s - "$APP_DIR"

echo "==================================="
echo "✅ Build and Packaging Complete!"
echo "You can launch the app using: open $APP_DIR"
echo "==================================="
