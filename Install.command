#!/bin/zsh
# Double-click installer for macCalendarWidget release archives.
set -euo pipefail

SCRIPT_DIR="${0:A:h}"

clear
cd "$SCRIPT_DIR"

if [[ ! -x "$SCRIPT_DIR/install.sh" ]]; then
    chmod +x "$SCRIPT_DIR/install.sh" 2>/dev/null || true
fi

"$SCRIPT_DIR/install.sh"

echo ""
echo "You can close this window."
read -r -k 1 "?Press any key to close..."
