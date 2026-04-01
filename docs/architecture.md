# Architecture

## Root scene

The template uses a small explicit root scene:

```text
Main
├── World
├── GUI
└── Systems
    ├── BrowserBridge
    └── RealtimeSocket
```

## Responsibilities

- `Main`: shell initialization, service wiring, and runtime config refresh
- `World`: neutral placeholder world content that is safe to replace
- `GUI`: template overlay that reports environment, bridge state, and config/session status
- `Systems`: local root-only services that do not belong in autoloads

## Autoload policy

Only these autoloads are approved:

- `AppState`
- `AudioService`
- `FeatureFlags`

Scene-local logic should stay in scenes and scripts under `game/scenes/` and `game/scripts/`.

## Service boundaries

- `game/scripts/services/browser_bridge.gd`: host-page message queue and analytics/fullscreen hooks
- `game/scripts/services/session_context.gd`: session normalization
- `game/scripts/network/realtime_socket.gd`: minimal WebSocket wrapper for future real-time features

## Browser bridge fit

The web shell exposes `window.KillatamataArcade`.

- Host-to-game messages are queued in JS.
- Godot polls and consumes those messages through `JavaScriptBridge`.
- Game-to-host messages are emitted back through the same bridge object and optional `postMessage` forwarding.

This keeps browser concerns out of gameplay code and gives the shell an explicit contract.
