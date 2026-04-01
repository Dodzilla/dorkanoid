#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/lib/common.sh"

ROOT="$(repo_root)"

if ! grep -Eq '^name="Linux Desktop"$' "${ROOT}/export_presets.cfg"; then
  cat <<'EOF'
Linux Desktop export is intentionally not configured in the starter template.
Add a "Linux Desktop" preset in Godot once you decide how the project should package desktop builds.
EOF
  exit 1
fi

cat <<'EOF'
Linux Desktop export preset exists, but this template treats desktop export as optional.
Run Godot export manually or expand this script once you add a real desktop preset to export_presets.cfg.
EOF
