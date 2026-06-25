#!/bin/zsh
# deploy.sh — собрать и надёжно обновить виджет
set -e

DERIVED=$(find ~/Library/Developer/Xcode/DerivedData -maxdepth 1 -name "macCalendarWidget-*" | head -1)
APP_SRC="$DERIVED/Build/Products/Debug/macCalendarWidget.app"
APP_DST="/Applications/macCalendarWidget.app"
LSREG="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"

echo "▶ Building..."
xcodebuild -scheme macCalendarWidget \
           -destination "platform=macOS" \
           -configuration Debug \
           clean build \
           2>&1 | grep -E "error:|BUILD|FAILED|warning:.*error" | grep -v "^$"

echo "▶ Killing running processes..."
pkill -f "macCalendarWidget" 2>/dev/null || true
# Kill the widget extension process specifically
pkill -f "macCalendarWidgetWidgetExtension" 2>/dev/null || true
sleep 1

echo "▶ Replacing app in /Applications..."
rm -rf "$APP_DST"
cp -Rf "$APP_SRC" "$APP_DST"

echo "▶ Re-registering with system..."
"$LSREG" -u "$APP_DST" 2>/dev/null || true   # unregister old
"$LSREG" -f "$APP_DST"                        # register new
pluginkit -a "$APP_DST/Contents/PlugIns/macCalendarWidgetWidgetExtension.appex" 2>/dev/null || true

echo "▶ Restarting widget host processes..."
# Kill WidgetKit extension host so it reloads the new binary
pkill -f "com.apple.widgetkit" 2>/dev/null || true
killall NotificationCenter 2>/dev/null || true
killall ControlCenter 2>/dev/null || true
sleep 2

echo "▶ Launching app..."
open "$APP_DST"
sleep 3

echo "▶ Verifying registration..."
pluginkit -m -v -p com.apple.widgetkit-extension 2>/dev/null | grep zinovev || echo "  (not yet visible — wait 5s and check Edit Widgets)"

echo ""
echo "✓ Done. Remove the widget and re-add it to see changes."
