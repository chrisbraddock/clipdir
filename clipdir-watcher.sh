#!/bin/zsh
# clipdir — copies the newest file in the watched folder to the macOS clipboard.
# Triggered by a LaunchAgent (FSEvents) when the folder contents change.

WATCH_DIR="${CLIPDIR_PATH:-$HOME/Desktop/clipdir}"

# Find the newest regular file (ignore hidden files)
newest=$(find "$WATCH_DIR" -maxdepth 1 -type f ! -name '.*' -print0 \
    | xargs -0 stat -f '%m %N' 2>/dev/null \
    | sort -rn \
    | head -1 \
    | cut -d' ' -f2-)

[ -z "$newest" ] && exit 0

ext="${newest##*.}"
ext_lower="${ext:l}"

case "$ext_lower" in
    png)
        osascript -e "set the clipboard to (read (POSIX file \"$newest\") as «class PNGf»)"
        ;;
    jpg|jpeg)
        osascript -e "set the clipboard to (read (POSIX file \"$newest\") as «class JPEG»)"
        ;;
    tiff|tif)
        osascript -e "set the clipboard to (read (POSIX file \"$newest\") as «class TIFF»)"
        ;;
    pdf)
        osascript -e "set the clipboard to (read (POSIX file \"$newest\") as «class PDF »)"
        ;;
    txt|md|csv|json|xml|yaml|yml|log|sh|zsh|bash|py|js|ts|html|css|toml|ini|cfg|conf|rb|go|rs|c|h|cpp|hpp|java|swift)
        pbcopy < "$newest"
        ;;
    *)
        # For other file types, put the file reference on the clipboard (paste-able in Finder)
        osascript -e "set the clipboard to (POSIX file \"$newest\")"
        ;;
esac
