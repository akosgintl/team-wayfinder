#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../_lib/fixture.sh"
use_base_fixture
# The team deleted the catalogue's "Preset: default" line (and the blank line after it).
sed -i -E '/^Preset:/,+1d' docs/agents/roles.md
if grep -q '^Preset:' docs/agents/roles.md; then
  echo "scaffold: Preset: line still in roles.md" >&2
  exit 1
fi
