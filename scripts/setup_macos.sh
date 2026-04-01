#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
GODOT_VERSION="4.6.1"
GODOT_DOWNLOAD_URL="https://godotengine.org/download/archive/4.6.1-stable/"
DEFAULT_GODOT_BIN="/Applications/Godot.app/Contents/MacOS/Godot"

print_header() {
  cat <<EOF
Tamata Template macOS Setup
===========================

This helper is for first-time setup on a Mac.
It can:
  - check Apple Command Line Tools
  - install Homebrew if needed
  - install Node.js if needed
  - create .env.local if missing

It will also open the official Godot ${GODOT_VERSION} download page if Godot is not installed yet.
EOF
}

pause_for_enter() {
  read -r -p "Press Enter to continue..."
}

confirm_continue() {
  local reply
  read -r -p "Continue with setup? [Y/n] " reply
  case "${reply:-Y}" in
    y|Y|yes|YES|"")
      return 0
      ;;
    *)
      echo "Setup cancelled."
      exit 0
      ;;
  esac
}

open_url() {
  local url="$1"
  if command -v open >/dev/null 2>&1; then
    open "${url}" >/dev/null 2>&1 || true
  fi
}

ensure_macos() {
  if [[ "$(uname -s)" != "Darwin" ]]; then
    cat <<EOF
This launcher is for macOS.

Manual requirements:
  - Godot ${GODOT_VERSION}
  - Godot ${GODOT_VERSION} export templates
  - node
  - git
  - curl
  - zip
  - unzip

Godot download page:
  ${GODOT_DOWNLOAD_URL}
EOF
    exit 1
  fi
}

ensure_command_line_tools() {
  if xcode-select -p >/dev/null 2>&1; then
    echo "Apple Command Line Tools: already installed"
    return 0
  fi

  echo
  echo "Apple Command Line Tools are not installed yet."
  echo "A macOS popup should appear. Complete that install, then come back here."
  xcode-select --install || true
  pause_for_enter

  if ! xcode-select -p >/dev/null 2>&1; then
    echo "Apple Command Line Tools still do not appear to be installed."
    echo "Please finish that installation, then run ./setup.command again."
    exit 1
  fi
}

setup_brew_env() {
  if command -v brew >/dev/null 2>&1; then
    return 0
  fi

  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
    return 0
  fi

  if [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
    return 0
  fi
}

ensure_homebrew() {
  setup_brew_env
  if command -v brew >/dev/null 2>&1; then
    echo "Homebrew: already installed"
    return 0
  fi

  echo
  echo "Homebrew is not installed yet."
  echo "The official Homebrew installer will run next."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  setup_brew_env

  if ! command -v brew >/dev/null 2>&1; then
    echo "Homebrew installation did not finish cleanly."
    echo "Please finish the Homebrew setup, then run ./setup.command again."
    exit 1
  fi
}

ensure_node() {
  if command -v node >/dev/null 2>&1; then
    echo "Node.js: already installed ($(node --version))"
    return 0
  fi

  echo "Installing Node.js with Homebrew..."
  brew install node
  echo "Node.js installed: $(node --version)"
}

ensure_repo_env_file() {
  if [[ -f "${ROOT}/.env.local" ]]; then
    echo ".env.local: already exists"
    return 0
  fi

  if [[ -f "${ROOT}/.env.example" ]]; then
    cp "${ROOT}/.env.example" "${ROOT}/.env.local"
    echo ".env.local: created from .env.example"
  fi
}

check_required_commands() {
  local missing=()
  local command_name

  for command_name in git curl zip unzip; do
    if ! command -v "${command_name}" >/dev/null 2>&1; then
      missing+=("${command_name}")
    fi
  done

  if [[ ${#missing[@]} -eq 0 ]]; then
    echo "Basic command line tools: ready"
    return 0
  fi

  echo "Missing command line tools: ${missing[*]}"
  echo "Please finish installing Apple Command Line Tools, then run ./setup.command again."
  exit 1
}

check_godot() {
  if [[ -x "${DEFAULT_GODOT_BIN}" ]]; then
    echo "Godot: found at ${DEFAULT_GODOT_BIN}"
    return 0
  fi

  if command -v godot >/dev/null 2>&1; then
    echo "Godot: found on PATH"
    return 0
  fi

  if command -v godot4 >/dev/null 2>&1; then
    echo "Godot: found on PATH as godot4"
    return 0
  fi

  echo
  echo "Godot ${GODOT_VERSION} is not installed yet, or it is not in the usual location."
  echo "Opening the official download page now:"
  echo "  ${GODOT_DOWNLOAD_URL}"
  open_url "${GODOT_DOWNLOAD_URL}"
}

print_next_steps() {
  cat <<EOF

Setup is ready.

Next steps:
  1. If you have not installed Godot yet, download Godot ${GODOT_VERSION} from:
     ${GODOT_DOWNLOAD_URL}
  2. On that same page, also download the export templates for Godot ${GODOT_VERSION}.
  3. Move Godot.app into /Applications.
  4. Open the project in Godot:
     ./scripts/dev.sh --editor
  5. Run the full project check:
     ./scripts/check_project.sh

If the repo cannot find Godot later, run:
  export GODOT_BIN="/Applications/Godot.app/Contents/MacOS/Godot"
EOF
}

main() {
  ensure_macos
  print_header
  echo
  confirm_continue
  ensure_command_line_tools
  ensure_homebrew
  ensure_node
  ensure_repo_env_file
  check_required_commands
  check_godot
  print_next_steps
}

main "$@"
