#!/usr/bin/env bash
# Build a throwaway plugin = core + one domain's skills, for eval cases that need a domain installed
# (`claude plugin eval` loads a single plugin). Prints the built plugin path.
# Usage: bash plugins/core/evals/with-domain.sh <domain> plugins/.eval-<domain>  (keep it under plugins/: the fixtures find tests/ by relative path; gitignored)
set -euo pipefail
domain="$1"; out="$2"
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
rm -rf "$out"; mkdir -p "$out"
cp -r "$repo/plugins/core/." "$out/"
rm -rf "$out/evals/results"
cp -r "$repo/plugins/$domain/skills/." "$out/skills/"
python -I - "$out/.claude-plugin/plugin.json" "$repo/plugins/$domain/skills" <<'PY'
import json, os, sys
p, src = sys.argv[1], sys.argv[2]
m = json.load(open(p, encoding="utf-8"))
m["skills"] += [f"./skills/{d}" for d in sorted(os.listdir(src))]
json.dump(m, open(p, "w", encoding="utf-8", newline=""), indent=2)
PY
echo "$out"
