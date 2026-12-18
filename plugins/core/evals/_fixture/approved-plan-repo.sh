#!/usr/bin/env bash
# The orders repo plus an approved minimal plan (date filter on GET /orders), committed.
set -euo pipefail
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$script_dir/orders-repo.sh"
mkdir -p docs/plans
cp -R "$script_dir/approved-plan/." docs/plans/
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "docs(plans): approved plan for the date filter"
