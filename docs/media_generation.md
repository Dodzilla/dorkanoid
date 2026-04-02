# Media Generation

## Default behavior

Use the local wrapper:

```bash
./scripts/generate_media.sh --type sprite --prompt "small fox pilot portrait" --out game/assets/generated/
```

The wrapper:

- reads `.env.example` and `.env.local`
- generates a local placeholder asset when `KILLATAMATA_USE_MOCK=true`
- submits an authenticated KillaTamata job when `KILLATAMATA_USE_MOCK=false` and `KILLATAMATA_API_KEY` is present
- supports both `image.generate` and `image.edit` jobs via `--edit-source <path>`
- polls to completion, downloads the output, and writes a metadata manifest alongside it
- converts music and SFX outputs into repo-friendly runtime formats when needed
- postprocesses isolated sprite outputs by keying checkerboard or chroma-green matte backgrounds, cropping dead padding, and bleeding edge colors into transparent pixels to avoid runtime halos
- writes files directly into the requested output directory

## Showcase batch

Generate the curated Dorkanoid media set with:

```bash
./scripts/generate_showcase_assets.sh
```

That script uses `concept/generated/concept_final.webp` as the style anchor and writes the runtime asset set directly into:

- `game/assets/art/`
- `game/assets/audio/`

## Square block review batch

Generate the square block candidate set with:

```bash
./scripts/generate_block_candidates.sh
```

That workflow:

- uses authenticated KT generation at `512x512` with no upscale
- creates `8` candidates for each entry in `game/data/block_catalog.json`
- writes candidate PNGs plus manifests into `game/assets/generated/block_candidates/`
- copies the first available candidate for each block into `game/assets/generated/block_candidates/selected/`
- builds a standalone review page at `game/assets/generated/block_candidates/review.html`

The generated review page lets you pick one candidate per block and copy the resulting selection JSON to the clipboard. Accepted gameplay sprites should then be promoted into `game/assets/art/` for runtime use.

## Output locations

- Development-time generated assets: `game/assets/generated/`
- Runtime-generated assets: `user://generated/`

## Manifest shape

Each run writes `*-manifest.json` with:

- request timestamp
- media type and prompt
- mock flag and helper mode
- KT task, job id, and effective input when running real jobs
- output path
- download and conversion details

## Safe usage rules

- Do not use production endpoints unless explicitly requested.
- Keep web assets lightweight.
- Save generated assets with stable, snake_case names.
- Commit only intentional starter assets.

## Intent

This helper is intentionally outside the Godot app runtime.

- The Godot app itself does not call the KillaTamata Jobs API.
- Media generation stays a development-time workflow.
- Mock mode still exists for fast smoke tests, but the repo also supports authenticated KT generation for real committed showcase assets.
