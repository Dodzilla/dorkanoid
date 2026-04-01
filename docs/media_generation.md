# Media Generation

## Default behavior

Use the local wrapper:

```bash
./scripts/generate_media.sh --type sprite --prompt "small fox pilot portrait" --out game/assets/generated/
```

The wrapper:

- reads `.env.example` and `.env.local`
- generates a local placeholder asset when `KILLATAMATA_USE_MOCK=true`
- writes files directly into the requested output directory
- writes a metadata manifest alongside the outputs

## Output locations

- Development-time generated assets: `game/assets/generated/`
- Runtime-generated assets: `user://generated/`

## Manifest shape

Each run writes `*-manifest.json` with:

- request timestamp
- media type and prompt
- mock flag and helper mode
- output path
- replacement guidance for agent-generated assets

## Safe usage rules

- Do not use production endpoints unless explicitly requested.
- Keep web assets lightweight.
- Save generated assets with stable, snake_case names.
- Commit only intentional starter assets.

## Intent

This helper is intentionally outside the Godot app runtime.

- The standalone template does not call the KillaTamata Jobs API.
- The helper exists to leave obvious placeholders and manifests in predictable locations.
- Real asset generation should happen through your development agent and repo-local skill, then replace the placeholder files intentionally.
