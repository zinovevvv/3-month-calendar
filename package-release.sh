#!/bin/zsh
# Build the release zip so the app and one-click installer stay together.
set -euo pipefail

ROOT_DIR="${0:A:h}"
APP_NAME="macCalendarWidget.app"
DIST_DIR="$ROOT_DIR/dist"
PAYLOAD_DIR="$DIST_DIR/macCalendarWidget"
ZIP_PATH="$DIST_DIR/macCalendarWidget.zip"
export COPYFILE_DISABLE=1

usage() {
    echo "Usage: ./package-release.sh /path/to/$APP_NAME"
    echo ""
    echo "Creates: $ZIP_PATH"
    exit 1
}

APP_SRC="${1:-}"
[[ -n "$APP_SRC" ]] || usage
APP_SRC="${APP_SRC:A}"

[[ -d "$APP_SRC" ]] || {
    echo "Error: app not found: $APP_SRC"
    exit 1
}

[[ -d "$APP_SRC/Contents/PlugIns/macCalendarWidgetWidgetExtension.appex" ]] || {
    echo "Error: widget extension is missing inside $APP_SRC"
    exit 1
}

rm -rf "$PAYLOAD_DIR" "$ZIP_PATH"
mkdir -p "$PAYLOAD_DIR"

cp -Rf "$APP_SRC" "$PAYLOAD_DIR/$APP_NAME"
cp "$ROOT_DIR/install.sh" "$PAYLOAD_DIR/install.sh"
cp "$ROOT_DIR/Install.command" "$PAYLOAD_DIR/Install.command"
chmod +x "$PAYLOAD_DIR/install.sh" "$PAYLOAD_DIR/Install.command"
xattr -cr "$PAYLOAD_DIR" 2>/dev/null || true
find "$PAYLOAD_DIR" -name '._*' -delete

(
    cd "$DIST_DIR"
    zip -qry -X "$ZIP_PATH" "macCalendarWidget"
)

echo "Created $ZIP_PATH"
