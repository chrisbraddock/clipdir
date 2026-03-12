#!/bin/zsh
# clipdir uninstaller
set -euo pipefail

PLIST_NAME="com.clipdir.watcher"
PLIST_PATH="$HOME/Library/LaunchAgents/${PLIST_NAME}.plist"
INSTALL_DIR="$HOME/.clipdir"

echo "Uninstalling clipdir..."

if launchctl list "$PLIST_NAME" &>/dev/null; then
    echo "→ Stopping watcher..."
    launchctl bootout "gui/$(id -u)/$PLIST_NAME" 2>/dev/null || true
fi

[ -f "$PLIST_PATH" ] && rm "$PLIST_PATH" && echo "→ Removed LaunchAgent"
[ -L "$HOME/Desktop/clipdir" ] && rm "$HOME/Desktop/clipdir" && echo "→ Removed Desktop symlink"
[ -d "$INSTALL_DIR" ] && rm -rf "$INSTALL_DIR" && echo "→ Removed $INSTALL_DIR"

echo ""
echo "✓ clipdir uninstalled."
echo "  Note: ~/clipdir was left in place — delete it manually if you like."
