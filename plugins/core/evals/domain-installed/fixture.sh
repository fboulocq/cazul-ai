#!/usr/bin/env bash
# Run against core + performance built by ../with-domain.sh; see RUNS.md run 60.
set -euo pipefail
exec bash "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../_fixture/orders-repo.sh"
