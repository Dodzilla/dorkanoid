# Testing

## Required checks

Run:

```bash
./scripts/check_project.sh
```

This validates:

- required files exist
- headless import succeeds
- the project boots briefly
- the local media helper still produces a smoke-test artifact and manifest
- web export succeeds and stages arcade bundle files

## Manual smoke checks

1. `./scripts/dev.sh --editor`
2. Press play and confirm the game shows:
   - the Dorkanoid splash panel
   - a playable one-level brick-breaker board
   - score, lives, and power-up HUD updates
3. In a browser export, verify:
   - the custom shell loads
   - host-to-game session updates do not break gameplay boot
   - game-to-host analytics events are emitted

## Asset workflow smoke

1. rerun `./scripts/generate_media.sh` with a small prompt
2. confirm it writes both an asset file and a `*-manifest.json`
3. if running real KT jobs, confirm the output file is downloaded and the manifest records the job id
