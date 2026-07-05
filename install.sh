#!/bin/zsh
# install.sh - installer for the pre-built GitHub Releases zip.
set -euo pipefail

APP_NAME="macCalendarWidget.app"
SCRIPT_DIR="${0:A:h}"
APP_SRC="$SCRIPT_DIR/$APP_NAME"
APP_DST="/Applications/$APP_NAME"
LSREG="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"
WIDGET_EXTENSION="$APP_DST/Contents/PlugIns/macCalendarWidgetWidgetExtension.appex"

fail() {
    echo ""
    echo "Error: $1"
    echo "Unzip macCalendarWidget.zip first, then run Install.command or install.sh from the extracted folder."
    exit 1
}

[[ -d "$APP_SRC" ]] || fail "$APP_NAME was not found next to this installer."
[[ -d "$APP_SRC/Contents/PlugIns/macCalendarWidgetWidgetExtension.appex" ]] || fail "Widget extension is missing inside $APP_NAME."

echo "Installing macCalendarWidget..."
echo ""

echo "1/5 Removing Gatekeeper quarantine flag..."
xattr -dr com.apple.quarantine "$SCRIPT_DIR" 2>/dev/null || true

echo "2/5 Closing old app copy if it is running..."
pkill -f "macCalendarWidget" 2>/dev/null || true
pkill -f "macCalendarWidgetWidgetExtension" 2>/dev/null || true
sleep 1

echo "3/5 Copying app to /Applications..."
rm -rf "$APP_DST"
cp -Rf "$APP_SRC" "$APP_DST"
xattr -dr com.apple.quarantine "$APP_DST" 2>/dev/null || true

echo "4/5 Registering the widget with macOS..."
"$LSREG" -u "$APP_DST" 2>/dev/null || true
"$LSREG" -f "$APP_DST"
pluginkit -a "$WIDGET_EXTENSION" 2>/dev/null || true
killall NotificationCenter 2>/dev/null || true
killall ControlCenter 2>/dev/null || true

echo "5/5 Launching the app..."
open "$APP_DST"

echo ""
echo "Done."
echo "Open Edit Widgets, search for Three Month Calendar, and add the Medium widget."
