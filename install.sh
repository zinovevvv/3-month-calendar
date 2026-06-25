#!/bin/zsh
# install.sh — для пользователей, скачавших готовый .zip из Releases
# For users who downloaded the pre-built zip from GitHub Releases
set -e

APP="macCalendarWidget.app"
DST="/Applications/$APP"
LSREG="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"

if [[ ! -d "$APP" ]]; then
    echo "Error: '$APP' not found in current directory."
    echo "Unzip the downloaded archive first, then run this script from the same folder."
    exit 1
fi

echo "▶ Removing quarantine attribute..."
xattr -dr com.apple.quarantine "$APP" 2>/dev/null || true

echo "▶ Installing to /Applications..."
rm -rf "$DST"
cp -Rf "$APP" "$DST"

echo "▶ Registering with system..."
"$LSREG" -f "$DST"
pluginkit -a "$DST/Contents/PlugIns/macCalendarWidgetWidgetExtension.appex" 2>/dev/null || true

echo "▶ Launching app..."
open "$DST"

echo ""
echo "✓ Done!"
echo "  → Click the clock in the menu bar → Edit Widgets"
echo "  → Find 'Three Month Calendar' and add it (Medium size)"
