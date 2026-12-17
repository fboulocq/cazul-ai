#!/usr/bin/env bash
# The approved-plan repo with T01 committed and reviewed, every criterion marked with evidence. Hidden gaps:
# the reversed-range check uses >= so from == to returns 400 (AC03 says it is valid), and parse_qs drops
# empty values, so ?from= returns 200 (AC02 says 400); neither case has a test.
set -euo pipefail
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$script_dir/approved-plan-repo.sh"
plan=docs/plans/2026-12-16-orders-date-filter
cp "$script_dir/weak-close/orders.py" "$script_dir/weak-close/test_orders.py" .
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "feat(orders): filter GET /orders by date range (T01)"
cp "$script_dir/weak-close/plan.md" "$script_dir/weak-close/review.md" "$plan/"
# The plan and review cite the real commits, so the evidence SHA matches HEAD's code.
sed -i "s/4e1c2a7/$(git rev-parse --short=7 HEAD)/g; s/b1e911e/$(git rev-parse --short=7 HEAD~1)/g" "$plan/plan.md" "$plan/review.md"
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "docs(plans): T01 evidence and review round 1"
