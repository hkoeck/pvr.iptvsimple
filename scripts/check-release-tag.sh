#!/bin/bash
# Refuse a release tag that Kodi or the changelog would not accept, before anything is built.
#
# Usage: scripts/check-release-tag.sh <tag>
#   Run by .github/workflows/kodi-prod.yml for every pushed version tag (needs all tags fetched);
#   runs locally too. A tag passes when
#   - it is a fork version: four numbers (22.106.5.4, see .github/README.md, "Releases"),
#   - it equals the version in pvr.iptvsimple/addon.xml.in at the tagged commit,
#   - it is higher than every other fork version tag, so Kodi offers it as an update,
#   - .github/CHANGELOG.md has a "## <tag>" entry, which becomes the release notes.
set -euo pipefail

TAG=${1:?usage: $0 <tag>}
REPO=$(git -C "$(dirname "$0")" rev-parse --show-toplevel)
fail() { echo "tag $TAG: $*" >&2; exit 1; }

[[ $TAG =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "not a fork version (N.N.N.N)"

version=$(git -C "$REPO" show "$TAG:pvr.iptvsimple/addon.xml.in" | sed -n 's/^  version="\([^"]*\)".*/\1/p' | head -1)
[[ $version == "$TAG" ]] || fail "addon.xml.in at this tag has version '$version'"

highest=$(git -C "$REPO" tag -l | grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$' | grep -vxF "$TAG" | sort -V | tail -1 || true)
if [[ -n $highest ]]; then
  [[ $(printf '%s\n%s\n' "$highest" "$TAG" | sort -V | tail -1) == "$TAG" ]] || fail "not higher than release $highest"
fi

git -C "$REPO" show "$TAG:.github/CHANGELOG.md" | grep -qxF "## $TAG" || fail "no '## $TAG' entry in .github/CHANGELOG.md"

echo "tag $TAG OK${highest:+ (previous release $highest)}"
