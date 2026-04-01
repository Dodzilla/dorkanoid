# Tamata Godot Template

Web-first Godot `4.6.1` starter repo for KillaTamata arcade projects.

This template is intentionally neutral. It boots into a clean shell with:

- a minimal `Main / World / GUI / Systems` scene layout
- approved autoloads only
- a custom web export shell and browser bridge
- a local config-driven shell startup flow
- repo-local agent instructions and media workflow helpers

It does not ship with a complex sample game. The default project is meant to be easy to replace and extend.

## Requirements

- Godot `4.6.1` at `/Applications/Godot.app/Contents/MacOS/Godot` or available on `PATH`
- matching Godot `4.6.1` export templates for web export
- `node` for the local asset helper

## Quick Start

Use this section if you are starting a brand new game from this template and want to get it running on your own machine.

The commands below assume you are using a terminal on macOS or Linux. This repo is currently documented and scripted primarily for macOS, including the default Godot path and export template location.

### 1. Create your new project folder from this template

There are a few normal ways to start:

If you created a new GitHub repo from this template:

```bash
cd ~/Documents/GitHub
git clone <your-new-repo-url> my-game
cd my-game
```

If you are cloning this template directly to experiment locally:

```bash
cd ~/Documents/GitHub
git clone <template-repo-url> my-game
cd my-game
```

If you downloaded a ZIP instead, unzip it first, then `cd` into the extracted folder.

When you are in the right folder, you should see files such as:

- `project.godot`
- `README.md`
- `scripts/`
- `game/`
- `web/`

You can confirm that with:

```bash
ls
```

### 2. Do the easy first-time setup

If you are on macOS and want the least intimidating path, use this:

1. Download Godot `4.6.1` from the official Godot page:
   [Godot 4.6.1 stable download page](https://godotengine.org/download/archive/4.6.1-stable/)
2. Download the standard Godot editor for macOS. Do not choose the `.NET` version for this template.
3. Extract the download and move `Godot.app` into your `Applications` folder.
4. In the repo folder you just cloned or unzipped, double-click `setup.command`.

If you prefer the terminal, run:

```bash
./setup.command
```

That launcher is meant for first-time setup. It will:

- help install Apple Command Line Tools if your Mac needs them
- help install Homebrew if your Mac needs it
- install `node` if it is missing
- create `.env.local` from `.env.example` if needed
- remind you where to get Godot `4.6.1` and the export templates

For web export, you also need the Godot `4.6.1` export templates. They are on the same official Godot page above.

This repo looks for Godot in this order:

1. the `GODOT_BIN` environment variable
2. `godot` on your `PATH`
3. `godot4` on your `PATH`
4. `/Applications/Godot.app/Contents/MacOS/Godot`

If Godot is installed but the scripts still cannot find it, set it manually:

```bash
export GODOT_BIN="/Applications/Godot.app/Contents/MacOS/Godot"
```

The export templates should be installed into:

```text
~/Library/Application Support/Godot/export_templates/4.6.1.stable/
```

### 3. Check your local environment file

This repo uses local config for shell startup by default. It does not require a local API just to boot.

If you used `setup.command`, this file was already created for you and you can move on to the next step.

Create your local override file:

```bash
cp .env.example .env.local
```

You usually do not need to change anything in `.env.local` just to get started. The defaults are:

- `TAMATA_ENVIRONMENT=local`
- `KILLATAMATA_WEBSOCKET_URL=ws://localhost:8787/ws`
- `TAMATA_PLAYER_NAME="Template Pilot"`

Keep `.env.local` for machine-specific changes and do not commit secrets into the repo.

### 4. Open the project in Godot

Open the template in the Godot editor:

```bash
./scripts/dev.sh --editor
```

On the first open, Godot may spend a short time importing assets and generating project metadata. That is normal.

Once the editor opens, this template should load as a neutral shell project rather than a finished sample game.

### 5. Run the project validation checks

Run the repo's full setup check:

```bash
./scripts/check_project.sh
```

This script verifies that:

- required project files exist
- headless Godot import works
- the project boots without obvious script/runtime errors
- the local asset helper writes placeholder outputs
- the web export succeeds and includes the arcade bundle files

If this command finishes with `All checks passed.`, your local setup is in good shape.

### 6. Run the project

After the editor is open and the checks pass, press Play in Godot to launch the main scene.

You should see the neutral shell boot successfully.

### 7. Export the web build

When you are ready to produce the arcade-ready web bundle, run:

```bash
./scripts/export_web.sh
```

This creates:

- `builds/web/release/`
- `builds/web/tamata-godot-template-arcade.zip`

The exported bundle includes:

- `arcade.release.json`
- `arcade_bridge.js`
- `arcade-cover.svg`

### 8. If something fails

Start with these common fixes:

- If Godot is not found, set `GODOT_BIN` to your Godot `4.6.1` binary.
- If export fails immediately, confirm the Godot `4.6.1` export templates are installed.

For more detail, see `docs/troubleshooting.md`.

## Repo map

- `game/scenes/app/`: entrypoint shell scenes
- `game/autoload/`: approved long-lived global services only
- `game/scripts/services/`: browser bridge and session helpers
- `game/scripts/network/`: WebSocket helpers
- `web/shell/`: custom web shell and JS bridge
- `docs/`: architecture, contract, media, deployment, testing

## AI setup

- `AGENTS.md` is the source of truth for machine-readable repo behavior.
- `CLAUDE.md` is intentionally thin and points back to `AGENTS.md`.
- `.cursor/rules/` contains concise Cursor rules.
- `.agents/skills/killatamata-media/` and `.claude/skills/killatamata-media/` provide repo-local media workflow guidance.

## Export output

`./scripts/export_web.sh` produces:

- an extracted web build at `builds/web/release/`
- an arcade submission ZIP at `builds/web/tamata-godot-template-arcade.zip`

The script stages `arcade.release.json`, `arcade_bridge.js`, and `arcade-cover.svg` into the exported bundle root.

## Docs

- `docs/architecture.md`
- `docs/arcade_contract.md`
- `docs/media_generation.md`
- `docs/deploy_web.md`
- `docs/testing.md`
- `docs/troubleshooting.md`
