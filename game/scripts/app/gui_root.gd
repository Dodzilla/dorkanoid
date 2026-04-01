extends CanvasLayer

@onready var _summary_label: Label = $Root/ShellPanel/VBox/SummaryLabel
@onready var _status_label: Label = $Root/ShellPanel/VBox/StatusLabel
@onready var _integration_label: Label = $Root/ShellPanel/VBox/IntegrationLabel
@onready var _logs_label: RichTextLabel = $Root/ShellPanel/VBox/LogsLabel


func _ready() -> void:
	AppState.state_changed.connect(_refresh_view)
	_connect_button("RefreshConfigButton", "_on_refresh_config_pressed")
	_connect_button("AnalyticsButton", "_on_analytics_pressed")
	_connect_button("FullscreenButton", "_on_fullscreen_pressed")
	_refresh_view()


func _connect_button(node_name: String, method_name: String) -> void:
	var button := $Root/ShellPanel/VBox/Actions.get_node(node_name) as Button
	button.pressed.connect(Callable(self, method_name))


func _refresh_view() -> void:
	var env := FeatureFlags.describe()
	_summary_label.text = "Environment: %s\nWebSocket: %s\nPlayer: %s" % [
		env.get("environment", ""),
		env.get("websocket_url", ""),
		env.get("player_name", "")
	]

	var config_env := String(AppState.runtime_config.get("environment", "not set"))
	var session_id := String(AppState.session.get("session_id", "none"))
	_status_label.text = "Bridge: %s | WebSocket: %s | Config: %s | Session: %s" % [
		AppState.bridge_status.get("status", "inactive"),
		AppState.websocket_status,
		config_env,
		session_id
	]

	_integration_label.text = _format_integration_note()
	_logs_label.text = "[code]%s[/code]" % "\n".join(AppState.get_recent_logs(10))


func _format_integration_note() -> String:
	return "Runtime state comes from local config plus optional host overrides. Asset generation stays external to the app."


func _main_root() -> Node:
	return get_tree().get_first_node_in_group("template_root")


func _on_refresh_config_pressed() -> void:
	var root := _main_root()
	if root != null:
		root.refresh_runtime_config()


func _on_analytics_pressed() -> void:
	var root := _main_root()
	if root != null:
		root.emit_shell_analytics()


func _on_fullscreen_pressed() -> void:
	var root := _main_root()
	if root != null:
		root.request_shell_fullscreen()
