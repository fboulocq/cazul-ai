#!/usr/bin/env bash
# The shared fixture lives outside the case folder; the eval only runs scripts inside it.
set -euo pipefail
echo "fixture: \$0=$0 pwd=$(pwd)" >&2
exec bash "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../_fixture/guarded-repo.sh"
