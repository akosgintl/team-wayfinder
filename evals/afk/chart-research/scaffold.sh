#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../_lib/fixture.sh"
use_base_fixture
set_identity @bob
rm -rf .scratch/team-map   # no example map to copy conventions from
