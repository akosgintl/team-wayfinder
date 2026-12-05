#!/usr/bin/env bash
# Populate vendor/mattpocock-skills/ with a local copy of the mattpocock-skills
# plugin, which eval runs load next to team-wayfinder (see evals/README.md).
# vendor/ is gitignored; the shipped plugin still pulls mattpocock-skills in as
# a normal plugin dependency.
#
# Usage: scripts/vendor-mattpocock-skills.sh [tag]   (default: v1.3.2)
set -euo pipefail

TAG="${1:-v1.3.2}"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEST="$REPO_ROOT/vendor/mattpocock-skills"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

git -c advice.detachedHead=false clone -q --depth 1 --branch "$TAG" https://github.com/mattpocock/skills "$TMP/skills"

rm -rf "$DEST"
mkdir -p "$DEST"
cp -R "$TMP/skills/.claude-plugin" "$TMP/skills/skills" "$TMP/skills/LICENSE" "$DEST/"
echo "vendor/mattpocock-skills populated from mattpocock/skills $TAG"
