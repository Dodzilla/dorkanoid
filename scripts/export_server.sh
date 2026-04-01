#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/lib/common.sh"

ROOT="$(repo_root)"

if ! grep -Eq '^dedicated_server=true$' "${ROOT}/export_presets.cfg"; then
  cat <<'EOF'
Dedicated server export is not configured yet.
Add a dedicated server preset in Godot when the project grows into a server-backed game.
EOF
  exit 1
fi

cat <<'EOF'
Dedicated server preset detected, but this template does not ship server export wiring by default.
Expand scripts/export_server.sh once you add server-specific assets and launch logic.
EOF

