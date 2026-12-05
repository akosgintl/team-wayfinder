# Shared scaffold helpers for team-wayfinder eval cases. Source this from a
# case's scaffold.sh (see evals/README.md). The scaffold runs with the empty run
# workspace as its working directory.
set -euo pipefail

EVALS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CASE_DIR="$(cd "$(dirname "${BASH_SOURCE[1]}")" && pwd)"

# Copy the shared fixture repo into the workspace, then the case's own
# overrides/ directory (if any) on top of it.
use_base_fixture() {
  cp -R "$EVALS_DIR/fixtures/base/." .
  if [ -d "$CASE_DIR/overrides" ]; then
    cp -R "$CASE_DIR/overrides/." .
  fi
}

# Set who runs the Session, e.g. `set_identity @carol`.
set_identity() {
  printf '%s\n' "$1" > .tracker/identity
}
