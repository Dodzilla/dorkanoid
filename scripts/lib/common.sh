#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
DEFAULT_GODOT_BIN="/Applications/Godot.app/Contents/MacOS/Godot"

repo_root() {
  printf '%s\n' "${REPO_ROOT}"
}

load_env() {
  if [[ -f "${REPO_ROOT}/.env.example" ]]; then
    set -a
    # shellcheck disable=SC1091
    source "${REPO_ROOT}/.env.example"
    set +a
  fi

  if [[ -f "${REPO_ROOT}/.env.local" ]]; then
    set -a
    # shellcheck disable=SC1091
    source "${REPO_ROOT}/.env.local"
    set +a
  fi
}

resolve_godot_bin() {
  if [[ -n "${GODOT_BIN:-}" && -x "${GODOT_BIN}" ]]; then
    printf '%s\n' "${GODOT_BIN}"
    return 0
  fi

  if command -v godot >/dev/null 2>&1; then
    command -v godot
    return 0
  fi

  if command -v godot4 >/dev/null 2>&1; then
    command -v godot4
    return 0
  fi

  if [[ -x "${DEFAULT_GODOT_BIN}" ]]; then
    printf '%s\n' "${DEFAULT_GODOT_BIN}"
    return 0
  fi

  return 1
}

require_godot() {
  local godot_bin
  if ! godot_bin="$(resolve_godot_bin)"; then
    echo "Could not find a Godot binary. Set GODOT_BIN or install Godot 4.6.1." >&2
    exit 1
  fi
  printf '%s\n' "${godot_bin}"
}

require_command() {
  local name="$1"
  if ! command -v "${name}" >/dev/null 2>&1; then
    echo "Missing required command: ${name}" >&2
    exit 1
  fi
}

ensure_artifacts_dir() {
  mkdir -p "${REPO_ROOT}/.artifacts"
}

export_templates_installed() {
  local template_dir="${HOME}/Library/Application Support/Godot/export_templates/4.6.1.stable"
  [[ -d "${template_dir}" ]] && find "${template_dir}" -type f | grep -q .
}

require_export_templates() {
  if ! export_templates_installed; then
    echo "Godot 4.6.1 export templates are not installed." >&2
    echo "Install Godot_v4.6.1-stable_export_templates.tpz into ~/Library/Application Support/Godot/export_templates/4.6.1.stable/." >&2
    exit 1
  fi
}

require_preset() {
  local preset_name="$1"
  if ! grep -Eq "^name=\"${preset_name}\"$" "${REPO_ROOT}/export_presets.cfg"; then
    echo "Missing export preset: ${preset_name}" >&2
    exit 1
  fi
}

run_godot_checked() {
  local label="$1"
  shift

  ensure_artifacts_dir
  local log_file="${REPO_ROOT}/.artifacts/${label}.log"

  set +e
  "$@" >"${log_file}" 2>&1
  local status=$?
  set -e

  cat "${log_file}"

  if [[ ${status} -ne 0 ]]; then
    echo "Godot command failed during ${label}." >&2
    exit "${status}"
  fi

  if grep -Eq 'SCRIPT ERROR:|Parse Error:|Compile Error:|ERROR: Failed to load script|Invalid call\.' "${log_file}"; then
    echo "Godot reported script or runtime errors during ${label}." >&2
    exit 1
  fi

  if grep -q 'ObjectDB instances leaked at exit' "${log_file}"; then
    echo "Godot reported leaked objects during ${label}." >&2
    exit 1
  fi
}
