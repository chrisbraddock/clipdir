#!/bin/zsh
# clipdir — watches a folder and copies the newest file to the macOS clipboard.
# Runs as a persistent process using fswatch.

WATCH_DIR="${CLIPDIR_PATH:-$HOME/clipdir}"

copy_to_clipboard() {
    local file="$1"

    # Skip hidden files and directories
    [ ! -f "$file" ] && return
    [[ "$(basename "$file")" == .* ]] && return

    local ext="${file##*.}"
    local ext_lower="${ext:l}"

    echo "[clipdir] $(date '+%H:%M:%S') copying: $(basename "$file")" >&2

    case "$ext_lower" in
        png)
            osascript -e "set the clipboard to (read (POSIX file \"$file\") as «class PNGf»)"
            ;;
        jpg|jpeg)
            osascript -e "set the clipboard to (read (POSIX file \"$file\") as «class JPEG»)"
            ;;
        tiff|tif)
            osascript -e "set the clipboard to (read (POSIX file \"$file\") as «class TIFF»)"
            ;;
        pdf)
            osascript -e "set the clipboard to (read (POSIX file \"$file\") as «class PDF »)"
            ;;
        txt|md|csv|json|xml|yaml|yml|log|sh|zsh|bash|py|js|ts|html|css|toml|ini|cfg|conf|rb|go|rs|c|h|cpp|hpp|java|swift)
            pbcopy < "$file"
            ;;
        *)
            osascript -e "set the clipboard to (POSIX file \"$file\")"
            ;;
    esac
}

echo "[clipdir] watching $WATCH_DIR" >&2

# Use fswatch to monitor for new/modified files (Created, Updated, Renamed)
# Close stdin so launchd doesn't hang on load
exec 0</dev/null
fswatch -0 --event Created --event Updated --event Renamed --event MovedTo "$WATCH_DIR" | while IFS= read -r -d '' event; do
    copy_to_clipboard "$event"
done
