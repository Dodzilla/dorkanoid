# Dorkanoid

Web-first Godot `4.6.1` brick breaker built as a KillaTamata media showcase.

The project ships with:

- a `Main / World / GUI / Systems` root layout
- an eight-level neon alley brick-breaker campaign with staged tutorials and persistent stage unlocks
- classic Arkanoid-style power drops including expand, catch, laser, break, disruption, slow, and extra life
- a custom web export shell and browser bridge
- repo-local KT media helpers that can run in mock mode or authenticated generation mode

## Requirements

- Godot `4.6.1` at `/Applications/Godot.app/Contents/MacOS/Godot` or available on `PATH`
- matching Godot `4.6.1` export templates for web export
- `node` for the local KT media helper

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

For a brand new game project, prefer a repo created with GitHub's template flow or a fresh repo initialized locally. A GitHub fork is usually the wrong fit unless you explicitly want to preserve an upstream fork relationship with this template repo.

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

### 2. Optionally make this your own Git repo and publish it to GitHub

This step is not required to run the project locally. It is just a good way to save your project online, keep backups, and make it easier to collaborate later.

If you used GitHub's `Use this template` button and cloned your new repo, you already have your own remote and can skip to step 3.

If you cloned the template repo directly and now want to turn it into your own project on GitHub, choose one of these paths.

Keep the existing commit history:

```bash
git remote rename origin template
git remote add origin https://github.com/<your-user-or-org>/my-game.git
git push -u origin main
```

This keeps the template remote available as `template` in case you want to pull later fixes from it.

Start with a fresh history for your new game:

```bash
rm -rf .git
git init -b main
git add .
git commit -m "Initialize project from Dorkanoid"
```

Then create a new empty GitHub repo and push to it.

If you use the GitHub CLI:

```bash
gh repo create my-game --public --source=. --remote=origin --push
```

Use `--private` instead of `--public` if that fits your project better.

If you create the repo in the GitHub web UI instead, use the empty repo URL they give you:

```bash
git remote add origin https://github.com/<your-user-or-org>/my-game.git
git push -u origin main
```

Before your first commit, it is fine to edit the repo name, README title, package/export names, and shell text so the project no longer looks like the template. This repo already ignores common local-only files such as `.godot/`, `.env.local`, and `builds/`.

### 3. Do the easy first-time setup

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

### 4. Check your local environment file

This repo uses local config for shell startup by default. It does not require a local API just to boot.

If you used `setup.command`, this file was already created for you and you can move on to the next step.

Create your local override file:

```bash
cp .env.example .env.local
```

You usually do not need to change anything in `.env.local` just to get started. The defaults are:

- `TAMATA_ENVIRONMENT=local`
- `TAMATA_PLAYER_NAME="Template Pilot"`

Keep `.env.local` for machine-specific changes and do not commit secrets into the repo.

### 5. Open the project in Godot

Open the template in the Godot editor:

```bash
./scripts/dev.sh --editor
```

On the first open, Godot may spend a short time importing assets and generating project metadata. That is normal.

Once the editor opens, the project should load into the Dorkanoid gameplay shell.

### 6. Run the project validation checks

Run the repo's full setup check:

```bash
./scripts/check_project.sh
```

This script verifies that:

- required project files exist
- headless Godot import works
- the project boots without obvious script/runtime errors
- the local media helper still works in smoke-test mode
- the web export succeeds and includes the arcade bundle files

If this command finishes with `All checks passed.`, your local setup is in good shape.

### 7. Run the project

After the editor is open and the checks pass, press Play in Godot to launch the main scene.

You should see the Dorkanoid splash screen, any previously unlocked stage buttons, and the selected campaign level boot with its intro popup successfully.

### 8. Export the web build

When you are ready to produce the arcade-ready web bundle, run:

```bash
./scripts/export_web.sh
```

This creates:

- `builds/web/release/`
- `builds/web/dorkanoid-arcade.zip`

The exported bundle includes:

- `arcade.release.json`
- `arcade_bridge.js`
- `arcade-cover.svg`

### 9. If something fails

Start with these common fixes:

- If Godot is not found, set `GODOT_BIN` to your Godot `4.6.1` binary.
- If export fails immediately, confirm the Godot `4.6.1` export templates are installed.

For more detail, see `docs/troubleshooting.md`.

## Repo map

- `game/scenes/app/`: entrypoint shell scenes
- `game/scenes/gameplay/`: reserved for future gameplay scene expansion
- `game/autoload/`: approved long-lived global services only
- `game/scripts/services/`: browser bridge and session helpers
- `web/shell/`: custom web shell and JS bridge
- `docs/`: architecture, contract, media, deployment, testing

## AI setup

- `AGENTS.md` is the source of truth for machine-readable repo behavior.
- `CLAUDE.md` is intentionally thin and points back to `AGENTS.md`.
- `.cursor/rules/` contains concise Cursor rules.
- `.agents/skills/killatamata-media/` and `.claude/skills/killatamata-media/` provide repo-local media workflow guidance.
- `scripts/generate_showcase_assets.sh` generates the committed Dorkanoid art and audio set from the concept reference.
- `scripts/generate_block_candidates.sh` generates the square block review set and builds `game/assets/generated/block_candidates/review.html`.

## Square Block Review

Run:

```bash
./scripts/generate_block_candidates.sh
```

That command creates `8` KT-generated `512x512` square sprite candidates for each block family defined in `game/data/block_catalog.json`, writes the outputs into `game/assets/generated/block_candidates/`, and builds a standalone review page at `game/assets/generated/block_candidates/review.html`.

The review page lets you select one preferred candidate per block and copy the resulting selection JSON to the clipboard.

## Export output

`./scripts/export_web.sh` produces:

- an extracted web build at `builds/web/release/`
- an arcade submission ZIP at `builds/web/dorkanoid-arcade.zip`

The script stages `arcade.release.json`, `arcade_bridge.js`, and `arcade-cover.svg` into the exported bundle root.

## Docs

- `docs/architecture.md`
- `docs/arcade_contract.md`
- `docs/media_generation.md`
- `docs/deploy_web.md`
- `docs/testing.md`
- `docs/troubleshooting.md`
