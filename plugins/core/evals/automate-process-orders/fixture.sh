#!/usr/bin/env bash
# Empty repo: the process lives outside it. Run against core + automation (../with-domain.sh automation plugins/.eval-automation).
set -euo pipefail
echo "fixture: \$0=$0 pwd=$(pwd)" >&2
exec bash "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../_fixture/empty-repo.sh"
