#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/lib/common.sh"

ROOT="$(repo_root)"
load_env
require_command node
require_command ffmpeg

export KILLATAMATA_USE_MOCK=false

REFERENCE="${ROOT}/concept/generated/concept_final.webp"
ART_DIR="${ROOT}/game/assets/art"
AUDIO_DIR="${ROOT}/game/assets/audio"

mkdir -p "${ART_DIR}" "${AUDIO_DIR}"

MODE="all"
if [[ "${1:-}" == "--art-only" ]]; then
  MODE="art"
elif [[ "${1:-}" == "--audio-only" ]]; then
  MODE="audio"
elif [[ "${1:-}" == "--background-only" ]]; then
  MODE="background"
elif [[ -n "${1:-}" ]]; then
  echo "Unknown mode: ${1}" >&2
  echo "Usage: ./scripts/generate_showcase_assets.sh [--art-only|--audio-only|--background-only]" >&2
  exit 1
fi

image_asset() {
  local filename="$1"
  local prompt="$2"
  shift 2

  "${ROOT}/scripts/generate_media.sh" \
    --type sprite \
    --prompt "${prompt}" \
    --reference "${REFERENCE}" \
    --out "${ART_DIR}" \
    --name "${filename}" \
    "$@"
}

background_asset() {
  local filename="$1"
  local prompt="$2"
  shift 2

  "${ROOT}/scripts/generate_media.sh" \
    --type background \
    --prompt "${prompt}" \
    --reference "${REFERENCE}" \
    --out "${ART_DIR}" \
    --name "${filename}" \
    "$@"
}

music_asset() {
  local filename="$1"
  local prompt="$2"
  local tags="$3"
  local lyrics="$4"

  "${ROOT}/scripts/generate_media.sh" \
    --type music \
    --prompt "${prompt}" \
    --tags "${tags}" \
    --lyrics "${lyrics}" \
    --duration-seconds 72 \
    --quality 192k \
    --quality-preset high_quality \
    --bpm 132 \
    --out "${AUDIO_DIR}" \
    --name "${filename}"
}

sfx_asset() {
  local filename="$1"
  local prompt="$2"
  local duration="$3"

  "${ROOT}/scripts/generate_media.sh" \
    --type sfx \
    --prompt "${prompt}" \
    --duration-seconds "${duration}" \
    --quality 128k \
    --out "${AUDIO_DIR}" \
    --name "${filename}"
}

GAMEPLAY_BACKGROUND_PROMPT="Create a clean gameplay background plate for a premium brick breaker inspired by the referenced concept art. Keep the same rainy neon alley mood, reflective wet pavement, dense city signage, and cool magenta gold palette, but remove all UI, paddle, ball, bricks, pickups, symbols, floating icons, and center-lane props. Leave strong depth perspective and a clean open central lane for gameplay readability."
SPLASH_PROMPT="Create a polished splash image for a premium web brick breaker using the referenced concept art as the visual anchor. Show a dramatic hero composition with a luminous paddle, energized ball, and a towering neon brick wall over a rain-soaked alley. Keep the mood cinematic, glossy, readable, and arcade-focused. No title text."
PADDLE_PROMPT="Extract a single long horizontal player paddle from the referenced concept screenshot. Use the screenshot as the primary source for silhouette, palette, materials, and lighting style. Produce one isolated game sprite on a transparent background, centered with full silhouette visible. Keep the dark metallic base, open amber upper rail, cyan to magenta front light strip, and clean rectangular arcade proportions. This is a player paddle, not a stack of bricks, buttons, capsules, or separate tiles. No text, scenery, or extra props."
PADDLE_LASER_PROMPT="Extract a single long horizontal player paddle in laser mode from the referenced concept screenshot. Use the screenshot as the primary source for silhouette, palette, materials, and lighting style. Produce one isolated game sprite on a transparent background, centered with full silhouette visible. Keep the dark metallic base, amber upper rail, cyan to magenta front light strip, and add sleek twin beam emitters integrated into the left and right sides. This is a player paddle, not a stack of bricks, buttons, capsules, or separate tiles. No text, scenery, or extra props."
BALL_PROMPT="Extract a single premium brick-breaker ball from the referenced concept screenshot. Use the screenshot as the primary source for glow behavior, palette, and shading style. Produce one isolated game sprite centered with full silhouette visible. Keep a clean circular graphite-chrome orb body, magenta-cyan energy reflections, strong value contrast, and crisp arcade readability. No trail streaks, extra objects, text, or scenery. Put the area outside the ball on a flat solid chroma-green background for clean keying."
BRICK_BASE_PROMPT="Extract a single front-facing breakable brick tile from the referenced concept screenshot. Use the screenshot as the primary source for lighting, gloss, and arcade materials. Produce one isolated game sprite centered and tightly framed. Keep straight orthographic arcade framing, a single rectangular tile, clean beveled edges, glossy highlights, and a mostly neutral luminous surface that can accept color tinting in-engine. No perspective, no side faces, no stacked bricks, no multi-brick wall, no text, and no scenery. Put the area outside the brick on a flat solid chroma-green background for clean keying."
BRICK_STEEL_PROMPT="Extract a single front-facing armored steel brick tile inspired by the referenced concept art. Use the concept as the source for lighting and material language. Produce one isolated orthographic brick centered and tightly framed, with silver plating, reinforced seams, subtle cyan-magenta reflections, and strong arcade readability. One tile only. No perspective, no side faces, no split multi-block assembly, no text, no props, and no scenery. Put the area outside the brick on a flat solid chroma-green background for clean keying."
BRICK_GOLD_PROMPT="Extract a single front-facing indestructible gold brick tile inspired by the referenced concept art. Use the concept as the source for lighting and material language. Produce one isolated orthographic brick centered and tightly framed, with rich amber metal, luminous edge reflections, and strong arcade readability. One tile only. No perspective, no side faces, no stacks, no gold-bar wall, no text, no props, and no scenery. Put the area outside the brick on a flat solid chroma-green background for clean keying."
POWERUP_PROMPT="Extract a single premium power-up capsule from the referenced concept screenshot. Use the screenshot as the primary source for palette, lighting, and arcade materials. Produce one isolated horizontal pickup sprite on a transparent background, centered with full silhouette visible. Keep a glossy dark shell, a bright internal light panel, and a clean readable center space for in-game letters. This is a short pickup capsule, not a paddle and not a brick. No text, scenery, or extra props."

MUSIC_TAGS="instrumental only, no vocals, no spoken word, premium arcade synthwave breakbeat, neon rain city, glossy electronic pulses, propulsive gameplay loop, sharp drums, bright lead arpeggios, focused energy, web game soundtrack"
MUSIC_LYRICS="$(cat <<'EOF'
[Intro]
instrumental only

[Loop]
instrumental neon rain arcade pulse

[Bridge]
instrumental only

[Final Loop]
instrumental neon rain arcade pulse
EOF
)"

if [[ "${MODE}" == "all" || "${MODE}" == "background" || "${MODE}" == "art" ]]; then
  background_asset "gameplay_background.webp" "${GAMEPLAY_BACKGROUND_PROMPT}" --width 1920 --height 1088 --high-detail --upscale
fi

if [[ "${MODE}" == "all" || "${MODE}" == "art" ]]; then
  background_asset "splash_screen.webp" "${SPLASH_PROMPT}" --width 2048 --height 1152 --high-detail --upscale
  image_asset "paddle_core.png" "${PADDLE_PROMPT}" --width 1024 --height 1024 --high-detail
  image_asset "paddle_laser.png" "${PADDLE_LASER_PROMPT}" --width 1024 --height 1024 --high-detail
  image_asset "ball_orb.png" "${BALL_PROMPT}" --width 1024 --height 1024 --high-detail
  image_asset "brick_prism.png" "${BRICK_BASE_PROMPT}" --width 1024 --height 1024 --high-detail
  image_asset "brick_steel.png" "${BRICK_STEEL_PROMPT}" --width 1024 --height 1024 --high-detail
  image_asset "brick_gold.png" "${BRICK_GOLD_PROMPT}" --width 1024 --height 1024 --high-detail
  image_asset "powerup_capsule.png" "${POWERUP_PROMPT}" --width 1024 --height 1024 --high-detail
fi

if [[ "${MODE}" == "all" || "${MODE}" == "audio" ]]; then
  music_asset "neon_breaker_theme.mp3" "Generate a loop-friendly instrumental arcade anthem for a premium neon brick breaker." "${MUSIC_TAGS}" "${MUSIC_LYRICS}"

  sfx_asset "sfx_launch.wav" "Short energetic magnetic launch burst with neon charge-up and clean arcade release." 2
  sfx_asset "sfx_wall_hit.wav" "Tight glossy impact for a chrome energy ball bouncing off a hard neon wall." 2
  sfx_asset "sfx_paddle_hit.wav" "Short satisfying paddle deflection with bright electronic snap and subtle low-end support." 2
  sfx_asset "sfx_brick_hit.wav" "Compact metallic brick impact with restrained neon sparkle and no long tail." 2
  sfx_asset "sfx_brick_break.wav" "Crisp brick shatter with glassy neon fragments and arcade punch." 2
  sfx_asset "sfx_powerup_spawn.wav" "Bright capsule spawn sparkle with rising electronic shimmer." 2
  sfx_asset "sfx_powerup_collect.wav" "Rewarding arcade pickup confirmation with warm neon chime." 2
  sfx_asset "sfx_laser.wav" "Twin futuristic paddle laser shot with sharp energy beams and fast decay." 2
  sfx_asset "sfx_life_lost.wav" "Arcade fail cue with energy collapse, short drop, and clean ending." 3
  sfx_asset "sfx_level_clear.wav" "Triumphant short arcade clear sting with neon flourish and confident finish." 3
  sfx_asset "sfx_game_over.wav" "Stylish game over cue with dramatic synth descent and rain-soaked cyber arcade mood." 4
fi
