#!/usr/bin/env bash
# Usage:
#   ./update.sh                  # prefetch hashes for all pinned versions in sources.json
#   ./update.sh --latest         # bump all plugins to their latest GitHub release
#   ./update.sh <id> <version>   # bump a single plugin to <version>
set -euo pipefail

dir=$(cd "$(dirname "$0")" && pwd)
sources="$dir/sources.json"

mode="pin"
target_id=""
target_ver=""

if [ "${1:-}" = "--latest" ]; then
  mode="latest"
elif [ "$#" -eq 2 ]; then
  mode="single"
  target_id="$1"
  target_ver="$2"
elif [ "$#" -ne 0 ]; then
  echo "Usage: $0 [--latest | <id> <version>]" >&2
  exit 1
fi

latest_tag() {
  local repo="$1"
  curl -fsSL "https://api.github.com/repos/$repo/releases/latest" | jq -r .tag_name
}

prefetch_plugin() {
  local id="$1"
  local repo="$2"
  local ver="$3"
  local base="https://github.com/$repo/releases/download/$ver"
  local files_json="{}"

  for file in manifest.json main.js styles.css; do
    local url="$base/$file"
    if [ "$file" = "styles.css" ]; then
      if ! curl -fsIL -o /dev/null "$url"; then
        continue
      fi
    fi
    echo "  prefetching $id@$ver/$file" >&2
    local hash
    hash=$(nix store prefetch-file --json "$url" | jq -r .hash)
    files_json=$(jq --arg f "$file" --arg h "$hash" '. + { ($f): $h }' <<<"$files_json")
  done

  jq -n \
    --arg repo "$repo" \
    --arg ver "$ver" \
    --argjson files "$files_json" \
    '{ repo: $repo, version: $ver, files: $files }'
}

updated=$(cat "$sources")

while IFS= read -r id; do
  if [ "$mode" = "single" ] && [ "$id" != "$target_id" ]; then
    continue
  fi

  repo=$(jq -r --arg id "$id" '.[$id].repo' <<<"$updated")
  ver=$(jq -r --arg id "$id" '.[$id].version' <<<"$updated")

  if [ "$mode" = "latest" ]; then
    ver=$(latest_tag "$repo")
  elif [ "$mode" = "single" ]; then
    ver="$target_ver"
  fi

  echo "$id -> $ver ($repo)" >&2
  entry=$(prefetch_plugin "$id" "$repo" "$ver")
  updated=$(jq --arg id "$id" --argjson entry "$entry" '.[$id] = $entry' <<<"$updated")
done < <(jq -r 'keys[]' <<<"$updated")

printf '%s\n' "$updated" >"$sources"
echo "Updated $sources"
