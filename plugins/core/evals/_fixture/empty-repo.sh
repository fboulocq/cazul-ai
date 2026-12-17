#!/usr/bin/env bash
# An empty Git repo with only a README line: no app, no `.cazul/`.
set -euo pipefail
printf '# Bakery orders\n' > README.md
git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "Initial commit"
