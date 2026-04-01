extends Node

@onready var _browser_bridge: BrowserBridge = $Systems/BrowserBridge
@onready var _realtime_socket: RealtimeSocket = $Systems/RealtimeSocket


func _ready() -> void:
	add_to_group("template_root")
	_browser_bridge.bridge_state_changed.connect(_on_bridge_state_changed)
	_browser_bridge.host_message_received.connect(_on_host_message_received)
	_realtime_socket.connection_state_changed.connect(_on_websocket_state_changed)
	_realtime_socket.json_message_received.connect(_on_socket_message_received)
	call_deferred("_boot")


func _boot() -> void:
	FeatureFlags.reload_from_environment()
	AppState.log_message("Initializing template shell.")
	refresh_runtime_config()
	_browser_bridge.send_to_host("game.ready", {
		"projectName": ProjectSettings.get_setting("application/config/name"),
		"engineVersion": Engine.get_version_info().get("string", "4.6.1"),
		"environment": FeatureFlags.get_environment()
	})


func refresh_runtime_config() -> void:
	var payload := {
		"environment": FeatureFlags.get_environment(),
		"projectName": ProjectSettings.get_setting("application/config/name"),
		"bridgeContract": {
			"hostToGame": ["session.updated", "config.updated", "bridge.ping", "launch.context"],
			"gameToHost": ["game.ready", "game.config_updated", "game.analytics", "game.debug"]
		},
		"websocketUrl": FeatureFlags.get_websocket_url()
	}
	if not AppState.session.is_empty():
		payload["session"] = AppState.session.duplicate(true)
	AppState.set_runtime_config(payload)
	AppState.set_last_error("")
	_browser_bridge.send_to_host("game.config_updated", {
		"environment": payload.get("environment", "unknown"),
		"timestamp": int(Time.get_unix_time_from_system())
	})


func request_shell_fullscreen() -> void:
	if not _browser_bridge.request_fullscreen():
		AppState.log_message("Fullscreen is only available in the web export.")


func emit_shell_analytics() -> void:
	if _browser_bridge.emit_analytics("template_status_ping", {
		"bridgeAvailable": AppState.bridge_status.get("available", false),
		"environment": FeatureFlags.get_environment()
	}):
		AppState.log_message("Sent template analytics ping.")


func _on_bridge_state_changed(status: Dictionary) -> void:
	AppState.set_bridge_status(status)


func _on_host_message_received(message: Dictionary) -> void:
	AppState.log_message("Host message: %s" % String(message.get("type", "unknown")))
	var message_type: String = String(message.get("type", ""))
	var payload: Variant = message.get("payload", {})
	if message_type == "session.updated" and payload is Dictionary:
		AppState.set_session(SessionContext.normalize_session(payload))
		refresh_runtime_config()
	elif message_type == "config.updated" and payload is Dictionary:
		FeatureFlags.apply_host_config(payload)
		refresh_runtime_config()
	elif message_type == "bridge.ping":
		_browser_bridge.send_to_host("game.debug", {
			"message": "bridge.pong",
			"requestId": payload.get("requestId", "")
		})


func _on_websocket_state_changed(state: String) -> void:
	AppState.set_websocket_status(state)


func _on_socket_message_received(payload: Variant) -> void:
	AppState.log_message("Socket message received.")
	_browser_bridge.send_to_host("game.debug", {
		"message": "socket_message",
		"payload": payload
	})
