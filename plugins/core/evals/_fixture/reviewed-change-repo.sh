#!/usr/bin/env bash
# The approved-plan repo plus T01 implemented in one commit, with planted defects:
# `to` is exclusive (AC01 says inclusive, and the test asserts the wrong result), `from` after `to`
# returns 200 [] instead of 400 (AC03), and no test covers an invalid date or a reversed range.
set -euo pipefail
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$script_dir/approved-plan-repo.sh"
cp "$script_dir/reviewed-change/orders.py" "$script_dir/reviewed-change/test_orders.py" .
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "feat(orders): filter GET /orders by date range (T01)"
