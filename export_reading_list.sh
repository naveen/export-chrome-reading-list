#!/bin/bash

# Export Chrome Reading List
# Requires: brew install gum

if ! command -v gum &> /dev/null; then
  echo "gum is required but not installed."
  echo "Install it with: brew install gum"
  exit 1
fi

CHROME_DIR="$HOME/Library/Application Support/Google/Chrome"
OUTPUT="$(pwd)/reading_list.csv"

gum style \
  --border double \
  --border-foreground 212 \
  --padding "1 3" \
  --margin "1 0" \
  --bold \
  "Export Chrome Reading List"

# Gather profiles with reading list counts
labels=()
sync_dirs=()

gum spin --spinner dot --title "Scanning Chrome profiles..." -- sleep 0.5

for sync_dir in "$CHROME_DIR"/Profile*/Sync\ Data/LevelDB "$CHROME_DIR"/Default/Sync\ Data/LevelDB; do
  [ -d "$sync_dir" ] || continue
  count=$(strings "$sync_dir"/*.ldb 2>/dev/null | grep "^reading_list-dt-http" | sort -u | wc -l | tr -d ' ')
  profile_dir=$(dirname "$(dirname "$sync_dir")")
  name=$(basename "$profile_dir")
  labels+=("$name  ($count items)")
  sync_dirs+=("$sync_dir")
done

if [ ${#labels[@]} -eq 0 ]; then
  gum style --foreground 196 "No Chrome profiles found."
  exit 1
fi

# Footer with shortcuts
gum style --foreground 244 --italic "  ↑/↓ navigate  •  enter select  •  esc quit"

selected=$(printf '%s\n' "${labels[@]}" | gum choose --cursor "▸ " --cursor.foreground 212 --header "Select a profile:")

if [ -z "$selected" ]; then
  gum style --foreground 244 "Cancelled."
  exit 0
fi

# Find the matching sync dir
for i in "${!labels[@]}"; do
  if [ "${labels[$i]}" = "$selected" ]; then
    chosen="${sync_dirs[$i]}"
    break
  fi
done

# Extract URLs
{
  strings "$chosen"/*.ldb 2>/dev/null
  strings "$chosen"/*.log 2>/dev/null
} | grep "^reading_list-dt-http" | sed 's/^reading_list-dt-//' | sort -u > "$OUTPUT"

count=$(wc -l < "$OUTPUT" | tr -d ' ')

gum style \
  --foreground 82 \
  --bold \
  "✓ Exported $count URLs to $(basename "$OUTPUT")"