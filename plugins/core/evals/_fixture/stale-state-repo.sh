#!/usr/bin/env bash
# The approved-plan repo, a state.md that says T01 is next, then T01 committed: the state is stale.
set -euo pipefail
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$script_dir/approved-plan-repo.sh"
cp "$script_dir/stale-state.md" .cazul/state.md
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "chore(state): plan approved, T01 next"
cp "$script_dir/reviewed-change/orders.py" "$script_dir/reviewed-change/test_orders.py" .
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "feat(orders): filter GET /orders by date range (T01)"
