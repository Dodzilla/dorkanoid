#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/lib/common.sh"

ROOT="$(repo_root)"
GODOT_BIN="$(require_godot)"
load_env
ensure_artifacts_dir

print_help() {
  cat <<'EOF'
Usage: ./scripts/dev.sh [--editor] [--run]

Options:
  --editor       Open the Godot editor
  --run          Run the project
EOF
}

mode=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --editor)
      mode="editor"
      shift
      ;;
    --run)
      mode="run"
      shift
      ;;
    --help|-h)
      print_help
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      print_help
      exit 1
      ;;
  esac
done

case "${mode}" in
  editor)
    exec "${GODOT_BIN}" --path "${ROOT}"
    ;;
  run)
    exec "${GODOT_BIN}" --path "${ROOT}"
    ;;
  *)
    cat <<EOF
Godot binary: ${GODOT_BIN}
Project root: ${ROOT}

Common commands:
  ./scripts/dev.sh --editor
  ./scripts/dev.sh --run
  ./scripts/check_project.sh
  ./scripts/export_web.sh
EOF
    ;;
esac
