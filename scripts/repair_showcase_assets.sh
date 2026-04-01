#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/lib/common.sh"

ROOT="$(repo_root)"
load_env
require_command node
require_command python3

export KILLATAMATA_USE_MOCK=false

REFERENCE="${ROOT}/concept/generated/concept_final.webp"
ART_DIR="${ROOT}/game/assets/art"

python3 "${ROOT}/tools/repair_sprites.py" \
  "${ART_DIR}/paddle_core.png" \
  "${ART_DIR}/paddle_laser.png" \
  "${ART_DIR}/ball_orb.png" \
  "${ART_DIR}/brick_prism.png" \
  "${ART_DIR}/powerup_capsule.png"

BALL_PROMPT="Create a premium brick-breaker ball sprite inspired by the referenced concept art. Produce one centered arcade ball only, with a perfect circular silhouette, glossy dark graphite core, crisp cyan and magenta energy highlights, strong value contrast, and minimal readable reflections that stay clear at gameplay size. No scenery, no extra shapes, no text, no checkerboard. Put the area outside the ball on a flat solid chroma-green background for clean keying."
BASE_BRICK_PROMPT="Create a single front-facing orthographic breakable base brick sprite for a brick breaker. Match the silhouette and framing contract of the clean brick reference image: one centered rectangular tile only, no perspective, no side faces, no stacked parts, and no multi-brick wall. Use premium neon arcade materials inspired by the concept art, with a mostly neutral light-silver to charcoal luminous surface designed to accept in-engine tinting, clean beveled edges, crisp highlights, and strong arcade readability. Put the area outside the brick on a flat solid chroma-green background for clean keying. No text and no scenery."
STEEL_PROMPT="Create a single front-facing orthographic armored steel brick sprite for a brick breaker. Match the silhouette, framing, and bevel language of the clean base brick reference image exactly: one centered rectangular tile only, no perspective, no side faces, no stacked parts, and no multi-brick wall. Use premium neon arcade steel materials inspired by the concept art: brushed silver plates, reinforced seams, crisp bevels, restrained cyan-magenta reflections, and strong readability. Put the area outside the brick on a flat solid chroma-green background for clean keying. No text and no scenery."
GOLD_PROMPT="Create a single front-facing orthographic indestructible gold brick sprite for a brick breaker. Match the silhouette, framing, and bevel language of the clean base brick reference image exactly: one centered rectangular tile only, no perspective, no side faces, no stacked bars, and no multi-brick wall. Use premium neon arcade materials inspired by the concept art: rich amber-gold metal, polished bevels, luminous edge reflections, and clean arcade readability. Put the area outside the brick on a flat solid chroma-green background for clean keying. No text and no scenery."
SPLASH_PROMPT="Use case: hero splash image cleanup for a web arcade game. Primary request: repair this splash illustration by removing the pause icon and any other baked-in HUD or UI artifacts while preserving the alley composition, glowing paddle, energized ball, brick wall, rain, reflections, and cinematic neon mood. Constraints: keep the current framing and visual energy; no UI icons; no title text; no watermark."

"${ROOT}/scripts/generate_media.sh" \
  --type sprite \
  --prompt "${BALL_PROMPT}" \
  --reference "${REFERENCE}" \
  --out "${ART_DIR}" \
  --name "ball_orb.png" \
  --width 1024 \
  --height 1024 \
  --high-detail

"${ROOT}/scripts/generate_media.sh" \
  --type sprite \
  --prompt "${BASE_BRICK_PROMPT}" \
  --reference "${REFERENCE}" \
  --reference "${ART_DIR}/brick_prism.png" \
  --out "${ART_DIR}" \
  --name "brick_prism.png" \
  --width 1024 \
  --height 1024 \
  --high-detail

"${ROOT}/scripts/generate_media.sh" \
  --type sprite \
  --prompt "${STEEL_PROMPT}" \
  --reference "${REFERENCE}" \
  --reference "${ART_DIR}/brick_prism.png" \
  --out "${ART_DIR}" \
  --name "brick_steel.png" \
  --width 1024 \
  --height 1024 \
  --high-detail

"${ROOT}/scripts/generate_media.sh" \
  --type sprite \
  --prompt "${GOLD_PROMPT}" \
  --reference "${REFERENCE}" \
  --reference "${ART_DIR}/brick_prism.png" \
  --out "${ART_DIR}" \
  --name "brick_gold.png" \
  --width 1024 \
  --height 1024 \
  --high-detail

"${ROOT}/scripts/generate_media.sh" \
  --type background \
  --prompt "${SPLASH_PROMPT}" \
  --reference "${REFERENCE}" \
  --edit-source "${ART_DIR}/splash_screen.webp" \
  --out "${ART_DIR}" \
  --name "splash_screen.webp" \
  --high-detail
