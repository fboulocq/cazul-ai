#!/usr/bin/env bash
# Shared .NET fixture; see RUNS.md run 66.
set -euo pipefail
exec bash "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../_fixture/dotnet-repo.sh"
