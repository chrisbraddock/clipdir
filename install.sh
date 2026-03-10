#!/bin/zsh
# clipdir installer — sets up the watched folder and LaunchAgent on macOS.
set -euo pipefail

CLIPDIR="${CLIPDIR_PATH:-$HOME/Desktop/clipdir}"
INSTALL_DIR="$HOME/.clipdir"
PLIST_NAME="com.clipdir.watcher"
PLIST_PATH="$HOME/Library/LaunchAgents/${PLIST_NAME}.plist"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "clipdir — auto-copy folder contents to clipboard"
echo ""

# Unload existing agent if present
if launchctl list "$PLIST_NAME" &>/dev/null; then
    echo "→ Stopping existing clipdir watcher..."
    launchctl unload "$PLIST_PATH" 2>/dev/null || true
fi

# Install watcher script
echo "→ Installing watcher to $INSTALL_DIR/"
mkdir -p "$INSTALL_DIR"
cp "$SCRIPT_DIR/clipdir-watcher.sh" "$INSTALL_DIR/clipdir-watcher.sh"
chmod +x "$INSTALL_DIR/clipdir-watcher.sh"

# Create watched folder
echo "→ Creating watched folder at $CLIPDIR/"
mkdir -p "$CLIPDIR"

# Create LaunchAgent plist
echo "→ Installing LaunchAgent..."
mkdir -p "$HOME/Library/LaunchAgents"
cat > "$PLIST_PATH" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>${PLIST_NAME}</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/zsh</string>
        <string>${INSTALL_DIR}/clipdir-watcher.sh</string>
    </array>
    <key>WatchPaths</key>
    <array>
        <string>${CLIPDIR}</string>
    </array>
    <key>EnvironmentVariables</key>
    <dict>
        <key>CLIPDIR_PATH</key>
        <string>${CLIPDIR}</string>
    </dict>
    <key>StandardOutPath</key>
    <string>/tmp/clipdir.log</string>
    <key>StandardErrorPath</key>
    <string>/tmp/clipdir.log</string>
</dict>
</plist>
EOF

# Load the agent
launchctl load "$PLIST_PATH"

echo ""
echo "✓ clipdir is running!"
echo "  Drop/copy/move any file into $CLIPDIR"
echo "  and it will be copied to your clipboard automatically."
echo ""
echo "  To uninstall: $INSTALL_DIR/uninstall.sh"
