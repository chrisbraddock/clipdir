#!/bin/zsh
# clipdir uninstaller
set -euo pipefail

PLIST_NAME="com.clipdir.watcher"
PLIST_PATH="$HOME/Library/LaunchAgents/${PLIST_NAME}.plist"
INSTALL_DIR="$HOME/.clipdir"

echo "Uninstalling clipdir..."

if launchctl list "$PLIST_NAME" &>/dev/null; then
    echo "→ Stopping watcher..."
    launchctl unload "$PLIST_PATH" 2>/dev/null || true
fi

[ -f "$PLIST_PATH" ] && rm "$PLIST_PATH" && echo "→ Removed LaunchAgent"
[ -d "$INSTALL_DIR" ] && rm -rf "$INSTALL_DIR" && echo "→ Removed $INSTALL_DIR"

echo ""
echo "✓ clipdir uninstalled."
echo "  Note: the watched folder was left in place — delete it manually if you like."
