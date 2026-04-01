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
- the local asset helper writes placeholder outputs
- web export succeeds and stages arcade bundle files

## Manual smoke checks

1. `./scripts/dev.sh --editor`
2. Press play and confirm the shell shows:
   - local environment state
   - bridge availability state
   - config status
3. In a browser export, verify:
   - the custom shell loads
   - host-to-game session updates appear in the shell state
   - game-to-host analytics events are emitted

## Asset workflow smoke

1. rerun `./scripts/generate_media.sh` with a small prompt
2. confirm it writes both an asset file and a `*-manifest.json`
3. replace the placeholder output through your development agent workflow if you want a real asset
