# Killatamata Godot Arcade Template

## Stack

- Godot `4.6.1`
- GDScript only
- Web export is primary

## Repo map

- `game/scenes/app/`: boot scene and top-level shell
- `game/autoload/`: `app_state.gd`, `audio_service.gd`, `feature_flags.gd`
- `game/scripts/services/browser_bridge.gd`: host-page bridge wrapper
- `game/scripts/services/session_context.gd`: session normalization
- `game/scripts/network/`: WebSocket helpers
- `web/shell/`: custom export shell and `arcade_bridge.js`
- `scripts/`: canonical commands for dev, checks, and export

## Commands

- Open editor: `./scripts/dev.sh --editor`
- Import headless: `./scripts/check_project.sh`
- Run game: `./scripts/dev.sh --run`
- Export web: `./scripts/export_web.sh`
- Install global skills: `./scripts/install_global_skills.sh`

## Rules

- Prefer scene-local logic over new autoloads.
- Keep the root structure simple: `Main / World / GUI / Systems`.
- Keep shell startup config local unless a real integration requires otherwise.
- Use WebSocket only for real-time state or collaboration.
- Keep browser bridge logic out of gameplay scripts.
- Do not call production KillaTamata endpoints in tests or demos by default.
- Keep asset generation outside the running app. Use the development agent workflow for real assets.
- Do not commit secrets or generated local artifacts.
- Update docs when commands, architecture, or contracts change.

## What Not To Do

- Do not add C#.
- Do not introduce a generic manager singleton.
- Do not hide required workflow steps in chat-only instructions.
- Do not add consumer-facing media generation UI to the shell.

## Acceptance Criteria

- Project imports without broken paths.
- Main scene runs and shows the neutral shell.
- Web export succeeds with the custom shell.
- The exported bundle includes `arcade.release.json`, `arcade_bridge.js`, and `arcade-cover.svg`.
- Docs reflect the current repo behavior.
