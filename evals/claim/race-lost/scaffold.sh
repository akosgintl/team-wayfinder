#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/../../_lib/fixture.sh"
use_base_fixture
set_identity @carol

# Stand in for @bob's session claiming the same ticket at the same moment: as
# soon as @carol's claim lands on ticket 03, @bob's lands too, so the ticket has
# two Assignees when @carol re-reads it.
#
# The watcher outlives this script, so it stops on its own: once the edit is
# made, once the run's workspace is gone (the harness deletes it when the run
# ends, unless --keep-temp), or after 11 minutes (the case's 600 s timeout plus
# a margin), whichever comes first.
#
# Linux-only: it relies on setsid and GNU sed -i.
ticket="$PWD/.scratch/team-map/issues/03-payment-provider-integration.md"
setsid nohup bash -c '
  f="$1"; end=$((SECONDS + 660))
  while [ "$SECONDS" -lt "$end" ] && [ -e "$f" ]; do
    if grep -qE "^Assignee:.*@carol" "$f" 2>/dev/null; then
      sed -i -E "s/^Assignee:.*$/Assignee: @bob, @carol/" "$f"
      exit 0
    fi
    sleep 0.05
  done
' race-watcher "$ticket" >/dev/null 2>&1 </dev/null &
