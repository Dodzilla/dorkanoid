#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/lib/common.sh"

ROOT="$(repo_root)"
GODOT_BIN="$(require_godot)"
load_env
require_command zip
require_export_templates
require_preset "Web"

RAW_DIR="${ROOT}/builds/web/raw"
RELEASE_DIR="${ROOT}/builds/web/release"
RAW_HTML="${RAW_DIR}/index.html"
FINAL_ZIP="${ROOT}/builds/web/tamata-godot-template-arcade.zip"

rm -rf "${RAW_DIR}" "${RELEASE_DIR}"
mkdir -p "${RAW_DIR}" "${RELEASE_DIR}"

run_godot_checked "export_import" "${GODOT_BIN}" --headless --path "${ROOT}" --import --quit
run_godot_checked "export_web" "${GODOT_BIN}" --headless --path "${ROOT}" --export-release "Web" "${RAW_HTML}"

cp -R "${RAW_DIR}/." "${RELEASE_DIR}/"
cp "${ROOT}/arcade.release.json" "${RELEASE_DIR}/arcade.release.json"
cp "${ROOT}/web/shell/arcade_bridge.js" "${RELEASE_DIR}/arcade_bridge.js"
cp "${ROOT}/web/shell/arcade-cover.svg" "${RELEASE_DIR}/arcade-cover.svg"

rm -f "${FINAL_ZIP}"
(
  cd "${RELEASE_DIR}"
  zip -qr "${FINAL_ZIP}" .
)

echo "Exported web release to ${RELEASE_DIR}"
echo "Created arcade submission ZIP at ${FINAL_ZIP}"
