#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/lib/common.sh"

ROOT="$(repo_root)"
load_env
require_command node

exec node "${ROOT}/tools/generate_block_candidates.mjs" "$@"
