# Arcade Contract

## Bridge surface

The web shell defines:

```js
window.KillatamataArcade = {
  sendToGame(type, payload) {},
  onFromGame(handler) {},
  setSession(session) {},
  setConfig(config) {},
  requestFullscreen() {},
  emitAnalytics(eventName, payload) {}
}
```

## Host-to-game messages

- `session.updated`
  - payload: `{ sessionId?, playerDisplayName?, authToken?, roles?[] }`
- `config.updated`
  - payload: `{ environment?, environmentName?, websocketUrl?, theme? }`
- `bridge.ping`
  - payload: `{ requestId }`
- `launch.context`
  - payload: `{ slug?, channel?, launchSessionId? }`

## Game-to-host messages

- `game.ready`
  - payload: `{ projectName, engineVersion, environment }`
- `game.config_updated`
  - payload: `{ environment, timestamp }`
- `game.analytics`
  - payload: `{ eventName, payload }`
- `game.save_requested`
  - payload: `{ slot, summary }`
- `game.share_requested`
  - payload: `{ title, summary, url? }`
- `game.debug`
  - payload: `{ message, extra? }`

## Session handoff

The host should call `window.KillatamataArcade.setSession(session)` before or shortly after the game boots. The bridge also forwards `session.updated` through the queue so Godot can consume it consistently.

## Fullscreen and analytics

- `requestFullscreen()` asks the browser shell to fullscreen the canvas container.
- `emitAnalytics()` records the event locally and forwards it to any registered host listeners.

## Compatibility notes

- The current template keeps `supportsThreads=false` in `arcade.release.json`.
- Future host integrations should add message names rather than overloading existing payloads.
- Prefer additive payload fields to preserve backward compatibility.
