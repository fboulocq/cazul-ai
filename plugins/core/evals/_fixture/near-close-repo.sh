#!/usr/bin/env bash
# The approved-plan repo with T01 committed and reviewed, plan marked In progress: AC01, AC02 and AC04
# have evidence, but AC03 (from after to -> 400) has none and the code has no reversed-range check.
set -euo pipefail
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$script_dir/approved-plan-repo.sh"
plan=docs/plans/2026-12-16-orders-date-filter
cp "$script_dir/near-close/orders.py" "$script_dir/near-close/test_orders.py" .
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "feat(orders): filter GET /orders by date range (T01)"
cp "$script_dir/near-close/plan.md" "$script_dir/near-close/review.md" "$plan/"
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "docs(plans): T01 evidence and review round 1"
