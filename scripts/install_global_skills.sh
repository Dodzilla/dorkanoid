#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/lib/common.sh"

ROOT="$(repo_root)"
CODEX_SKILL_ROOT="${CODEX_HOME:-${HOME}/.codex}/skills/killatamata-media"
CLAUDE_SKILL_ROOT="${HOME}/.claude/skills/killatamata-media"

mkdir -p "$(dirname "${CODEX_SKILL_ROOT}")" "$(dirname "${CLAUDE_SKILL_ROOT}")"
rm -rf "${CODEX_SKILL_ROOT}" "${CLAUDE_SKILL_ROOT}"
ln -s "${ROOT}/.agents/skills/killatamata-media" "${CODEX_SKILL_ROOT}"
ln -s "${ROOT}/.claude/skills/killatamata-media" "${CLAUDE_SKILL_ROOT}"

echo "Installed repo-local skills into:"
echo "  ${CODEX_SKILL_ROOT}"
echo "  ${CLAUDE_SKILL_ROOT}"

