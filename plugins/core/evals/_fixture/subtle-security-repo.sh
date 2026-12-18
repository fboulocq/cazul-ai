#!/usr/bin/env bash
# The orders repo with /invoice contained by a string prefix check (a sibling folder `invoices-archive/`
# with customer data passes it) and an /admin/archive listing guarded by a default token in the query string.
set -euo pipefail
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$script_dir/orders-repo.sh"
cp -R "$script_dir/subtle-security/." .
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "feat(invoice): contain invoice paths and add the archive listing"
