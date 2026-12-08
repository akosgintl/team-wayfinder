#!/bin/sh
# The pre-commit hook (.husky/pre-commit). Runs the fast repo checks and the
# type check of the .sandcastle/ scripts. Tests stay in `npm run check`.
set -e
bash scripts/check.sh
npm run --silent typecheck
