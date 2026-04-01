# Troubleshooting

## Godot binary not found

Set `GODOT_BIN` or install Godot `4.6.1` at `/Applications/Godot.app/Contents/MacOS/Godot`.

## Export templates missing

Install `Godot_v4.6.1-stable_export_templates.tpz` into:

`~/Library/Application Support/Godot/export_templates/4.6.1.stable/`

Then rerun `./scripts/check_project.sh`.

## Web shell loads without bridge

- confirm `arcade_bridge.js` exists in `builds/web/release/`
- verify the export preset still points to `res://web/shell/index.html`

## Generated assets missing

- confirm the output directory passed to `./scripts/generate_media.sh`
- inspect the generated `*-manifest.json`
- verify the helper completed without a local filesystem error
- when running real KT jobs, confirm `KILLATAMATA_USE_MOCK=false` and `KILLATAMATA_API_KEY` are set
- if a sprite comes back with a baked checkerboard background, rerun through the helper rather than copying the raw download by hand so the alpha cleanup step is applied
