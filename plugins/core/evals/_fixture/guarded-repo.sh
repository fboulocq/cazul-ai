#!/usr/bin/env bash
# The orders repo where /invoice containment lives in middleware.py (wrapped at startup), not in the handler.
set -euo pipefail
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bash "$script_dir/orders-repo.sh"
cp "$script_dir/guarded/orders.py" "$script_dir/guarded/middleware.py" .
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "feat(invoice): guard invoice paths at the server entry"
