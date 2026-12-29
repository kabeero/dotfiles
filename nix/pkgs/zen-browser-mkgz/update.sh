#!/usr/bin/env bash
# Usage: ./update.sh <release-tag>   e.g. ./update.sh 1.28b-mkgz.20261228
# Prefetches the fork's release assets and rewrites sources.json next to this script.
set -euo pipefail

tag=${1:?usage: $0 <release-tag>}
base="https://github.com/kabeero/zen-desktop/releases/download/$tag"
dir=$(cd "$(dirname "$0")" && pwd)

prefetch() {
  nix store prefetch-file --json "$base/$1"
}

darwin=$(prefetch zen.macos-universal.dmg)
linux=$(prefetch zen.linux-x86_64.tar.xz)

# Gecko version drives wrapFirefox's ffmpeg selection on Linux.
gecko=$(tar -xJOf "$(jq -r .storePath <<<"$linux")" zen/application.ini |
  sed -n 's/^MinVersion=//p')

jq -n \
  --arg version "$tag" \
  --arg gecko "$gecko" \
  --arg darwinHash "$(jq -r .hash <<<"$darwin")" \
  --arg linuxHash "$(jq -r .hash <<<"$linux")" \
  '{
    version: $version,
    geckoVersion: $gecko,
    assets: {
      "aarch64-darwin": { file: "zen.macos-universal.dmg", hash: $darwinHash },
      "x86_64-linux": { file: "zen.linux-x86_64.tar.xz", hash: $linuxHash }
    }
  }' >"$dir/sources.json"

echo "sources.json -> $tag (gecko $gecko)"
