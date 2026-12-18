#!/usr/bin/env bash
# The shared fixture lives outside the case folder; the eval only runs scripts inside it.
set -euo pipefail
exec bash "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../_fixture/reviewed-change-repo.sh"
