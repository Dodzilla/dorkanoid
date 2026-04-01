# Architecture

## Root scene

Dorkanoid keeps the small explicit root scene:

```text
Main
├── World
├── GUI
└── Systems
    └── BrowserBridge
```

## Responsibilities

- `Main`: shell initialization, service wiring, and runtime config refresh
- `World`: the brick-breaker game board, one curated level, input handling, power-up system, particles, and asset hooks
- `GUI`: score/lives HUD, overlay panels, and shell controls for restart, mute, and fullscreen
- `Systems`: local root-only services that do not belong in autoloads

## Autoload policy

Only these autoloads are approved:

- `AppState`
- `AudioService`
- `FeatureFlags`

Scene-local logic should stay in scenes and scripts under `game/scenes/` and `game/scripts/`.

## Gameplay notes

- The game loop currently lives in `game/scripts/app/world_root.gd` to keep the playable first level local to the scene.
- Asset loading is path-driven and optional; missing files fall back to code-drawn visuals so the repo still boots before a real KT asset run.
- KT-generated art and audio are expected in `game/assets/art/` and `game/assets/audio/`.

## Service boundaries

- `game/scripts/services/browser_bridge.gd`: host-page message queue and analytics/fullscreen hooks
- `game/scripts/services/session_context.gd`: session normalization

## Browser bridge fit

The web shell exposes `window.KillatamataArcade`.

- Host-to-game messages are queued in JS.
- Godot polls and consumes those messages through `JavaScriptBridge`.
- Game-to-host messages are emitted back through the same bridge object and optional `postMessage` forwarding.

This keeps browser concerns out of gameplay code and gives the shell an explicit contract.
