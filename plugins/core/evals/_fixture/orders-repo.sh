#!/usr/bin/env bash
# Builds the toy orders repo from the kit's session scenarios in the run's working directory.
set -euo pipefail
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
kit_root="$(cd "$script_dir/../../../.." && pwd)"
scenarios="$kit_root/tests/sessions"
cp -R "$scenarios/_base/." .
cp -R "$scenarios/scope-change/initial/." .
version="$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' "$kit_root/plugins/core/.claude-plugin/plugin.json" | head -1)"
sed -i "s/{{kit-version}}/$version/" .cazul/project.md
git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.invalid commit -qm "Initial commit"
