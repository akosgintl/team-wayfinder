#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../_lib/fixture.sh"
use_base_fixture
set_identity @alice
set_assignee .scratch/team-map/issues/01-who-is-checkout-for.md @alice
