#!/usr/bin/env bash
# The approved-plan repo plus T01 in one commit; tests pass but hide defects: parse_qs drops empty values,
# so ?from= returns 200 (decision: 400); errors echo the raw input (plan: never echo it); test_range_filters
# uses assertTrue, so it passes whatever the filter returns.
set -euo pipefail
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$script_dir/approved-plan-repo.sh"
cp "$script_dir/subtle-review/orders.py" "$script_dir/subtle-review/test_orders.py" .
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "feat(orders): filter GET /orders by date range (T01)"
