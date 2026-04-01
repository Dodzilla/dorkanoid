---
name: killatamata-media
description: Generate game-ready media assets for this Godot project using the Killatamata media workflow. Use for sprites, backgrounds, UI art, music, and SFX. Do not use for gameplay logic, scene refactors, or networking tasks.
---

1. Read `docs/media_generation.md` and `docs/asset_style.md`.
2. Use `./scripts/generate_media.sh` rather than making ad hoc HTTP calls.
3. Save outputs plus prompt and metadata manifests.
4. Put development-time generated assets in `game/assets/generated/`.
5. Put runtime-generated assets in `user://generated/`.
6. Use the mock/local environment by default.
7. Do not call production endpoints unless explicitly requested.
8. Keep generated asset sizes and formats friendly to web export.

