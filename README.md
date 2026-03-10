# clipdir

A magic folder that automatically copies its newest file to your macOS clipboard.

Drop, copy, or move any file into the folder — it lands on your clipboard instantly. Uses macOS FSEvents (kernel-level file watching), not polling.

## How it works

- A LaunchAgent watches `~/Desktop/clipdir/` for changes
- When a file appears, the newest file is copied to the system clipboard
- **Images** (png, jpg, tiff) → copied as image data — paste into any app
- **Text files** (txt, md, json, py, etc.) → file contents copied as text
- **PDFs** → copied as PDF data
- **Other files** → copied as a file reference — paste in Finder

## Install

```bash
git clone https://github.com/chrisbraddock/clipdir.git
cd clipdir
./install.sh
```

Or with curl:

```bash
curl -fsSL https://raw.githubusercontent.com/chrisbraddock/clipdir/main/install.sh | zsh
```

### Custom folder location

```bash
CLIPDIR_PATH="$HOME/my-clip-folder" ./install.sh
```

## Uninstall

```bash
~/.clipdir/uninstall.sh
```

## Requirements

- macOS (uses `launchd`, `pbcopy`, `osascript`)
- Zsh

## License

MIT
