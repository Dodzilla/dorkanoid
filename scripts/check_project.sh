#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/lib/common.sh"

ROOT="$(repo_root)"
GODOT_BIN="$(require_godot)"
load_env
require_command node
require_command unzip
require_command zip
require_export_templates

required_files=(
  "${ROOT}/project.godot"
  "${ROOT}/export_presets.cfg"
  "${ROOT}/arcade.release.json"
  "${ROOT}/web/shell/index.html"
  "${ROOT}/web/shell/arcade_bridge.js"
  "${ROOT}/game/scenes/app/main.tscn"
  "${ROOT}/tools/generate_media.mjs"
)

for file in "${required_files[@]}"; do
  if [[ ! -f "${file}" ]]; then
    echo "Missing required file: ${file}" >&2
    exit 1
  fi
done

echo "==> Headless import"
run_godot_checked "check_import" "${GODOT_BIN}" --headless --path "${ROOT}" --import --quit

echo "==> Headless boot smoke"
run_godot_checked "check_boot" "${GODOT_BIN}" --headless --path "${ROOT}" --quit-after 30

echo "==> Local asset helper smoke"
rm -rf "${ROOT}/.artifacts/check_media"
node "${ROOT}/tools/generate_media.mjs" \
  --type sprite \
  --prompt "status badge silhouette" \
  --out "${ROOT}/.artifacts/check_media" >/dev/null

find "${ROOT}/.artifacts/check_media" -name '*-manifest.json' -print -quit | grep -q .

echo "==> Web export smoke"
"${ROOT}/scripts/export_web.sh" >/dev/null

[[ -f "${ROOT}/builds/web/release/index.html" ]]
[[ -f "${ROOT}/builds/web/release/arcade.release.json" ]]
[[ -f "${ROOT}/builds/web/release/arcade_bridge.js" ]]
[[ -f "${ROOT}/builds/web/release/arcade-cover.svg" ]]
[[ -f "${ROOT}/builds/web/tamata-godot-template-arcade.zip" ]]

echo "All checks passed."
