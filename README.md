# 📖 Chrome Reading List Exporter

A tiny CLI tool that exports your Chrome Reading List to a CSV file.

Chrome doesn't offer a built-in way to export your Reading List, and the data is buried in a Sync Data LevelDB store. This script digs it out for you.

![Made with Gum](https://img.shields.io/badge/made%20with-gum-ff69b4)
![macOS](https://img.shields.io/badge/platform-macOS-blue)
![Bash](https://img.shields.io/badge/shell-bash-green)

## Demo

```
┌───────────────────────────────────┐
│                                   │
│   Export Chrome Reading List      │
│                                   │
└───────────────────────────────────┘

  ↑/↓ navigate  •  enter select  •  esc quit

  ▸ Profile 1  (12 items)
    Profile 5  (150 items)
    Profile 8  (3 items)

✓ Exported 150 URLs to reading_list.csv
```

## Prerequisites

- macOS (uses Chrome's macOS storage paths)
- [Gum](https://github.com/charmbracelet/gum) — for the interactive UI

```bash
brew install gum
```

## Install

```bash
git clone https://github.com/YOUR_USERNAME/chrome-reading-list-export.git
cd chrome-reading-list-export
chmod +x export_reading_list.sh
```

## Usage

```bash
./export_reading_list.sh
```

The script will:

1. Scan all Chrome profiles on your machine
2. Show an interactive picker with the number of Reading List items per profile
3. Export the selected profile's Reading List URLs to `reading_list.csv` in your current directory

## How it works

Chrome stores Reading List entries in a LevelDB database inside each profile's `Sync Data` directory. The script uses `strings` to extract entries prefixed with `reading_list-dt-`, deduplicates them, and writes the URLs to a CSV.

**Path scanned:**
```
~/Library/Application Support/Google/Chrome/{Profile}/Sync Data/LevelDB/*.ldb
```

## Output

A plain CSV file with one URL per line:

```
https://example.com/article-one
https://example.com/article-two
https://example.com/article-three
```

## Limitations

- **macOS only** — Chrome stores data in different paths on Windows/Linux. PRs welcome.
- **Titles may not be available** — the LevelDB `strings` extraction reliably gets URLs but not always the associated page titles.
- **Truncated URLs** — some long URLs may be split across LevelDB blocks and appear truncated.
- **Chrome must have synced** — the Reading List lives in Sync Data, so it requires a signed-in Chrome profile with sync enabled.

## License

MIT
