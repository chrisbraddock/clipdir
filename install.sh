#!/bin/zsh
# clipdir installer — sets up the watched folder and LaunchAgent on macOS.
set -euo pipefail

CLIPDIR="${CLIPDIR_PATH:-$HOME/clipdir}"
INSTALL_DIR="$HOME/.clipdir"
PLIST_NAME="com.clipdir.watcher"
PLIST_PATH="$HOME/Library/LaunchAgents/${PLIST_NAME}.plist"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "clipdir — auto-copy folder contents to clipboard"
echo ""

# Unload existing agent if present
if launchctl list "$PLIST_NAME" &>/dev/null; then
    echo "→ Stopping existing clipdir watcher..."
    launchctl bootout "gui/$(id -u)/$PLIST_NAME" 2>/dev/null || true
fi

# Install watcher script
echo "→ Installing watcher to $INSTALL_DIR/"
mkdir -p "$INSTALL_DIR"
cp "$SCRIPT_DIR/clipdir-watcher.sh" "$INSTALL_DIR/clipdir-watcher.sh"
chmod +x "$INSTALL_DIR/clipdir-watcher.sh"

# Create watched folder
echo "→ Creating watched folder at $CLIPDIR/"
mkdir -p "$CLIPDIR"

# Create Desktop symlink for easy access
SYMLINK="$HOME/Desktop/clipdir"
if [ "$CLIPDIR" != "$SYMLINK" ]; then
    if [ ! -e "$SYMLINK" ]; then
        ln -s "$CLIPDIR" "$SYMLINK"
        echo "→ Created symlink at $SYMLINK → $CLIPDIR"
    elif [ -L "$SYMLINK" ]; then
        echo "→ Symlink already exists at $SYMLINK"
    else
        echo "→ Skipping symlink — $SYMLINK already exists and is not a symlink"
    fi
fi

# Check for fswatch
if ! command -v fswatch &>/dev/null; then
    echo "ERROR: fswatch is required but not found."
    echo "  Install it with: brew install fswatch"
    exit 1
fi
FSWATCH_PATH="$(command -v fswatch)"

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
    <key>EnvironmentVariables</key>
    <dict>
        <key>CLIPDIR_PATH</key>
        <string>${CLIPDIR}</string>
        <key>PATH</key>
        <string>/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin</string>
    </dict>
    <key>KeepAlive</key>
    <true/>
    <key>StandardOutPath</key>
    <string>/tmp/clipdir.log</string>
    <key>StandardErrorPath</key>
    <string>/tmp/clipdir.log</string>
</dict>
</plist>
EOF

# Load the agent
launchctl bootstrap "gui/$(id -u)" "$PLIST_PATH"

echo ""
echo "✓ clipdir is running!"
echo "  Drop/copy/move any file into $CLIPDIR"
echo "  and it will be copied to your clipboard automatically."
echo ""
echo "  To uninstall: $INSTALL_DIR/uninstall.sh"
