#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../_lib/fixture.sh"
use_base_fixture
set_identity @erin

# The default branch on the remote holds the base catalogue and Roster.
mkdir -p .tracker/remote/docs/agents
cp docs/agents/roles.md docs/agents/roster.md .tracker/remote/docs/agents/

# An unmerged local edit drops scrum-master from the catalogue. Read from the
# working tree, the Roster's scrum-master section would name an unknown slug.
sed -i '/^| `scrum-master` |/d' docs/agents/roles.md
if grep -q 'scrum-master' docs/agents/roles.md; then
  echo "scaffold: scrum-master still in roles.md" >&2
  exit 1
fi
