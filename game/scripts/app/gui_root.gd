extends CanvasLayer

var _world = null

@onready var _score_label: Label = $Root/SidePanel/Padding/Column/ScoreValue
@onready var _lives_label: Label = $Root/SidePanel/Padding/Column/LivesValue
@onready var _status_label: Label = $Root/SidePanel/Padding/Column/StatusValue
@onready var _power_label: Label = $Root/SidePanel/Padding/Column/PowerValue
@onready var _overlay_panel: PanelContainer = $Root/SidePanel/Padding/Column/OverlayPanel
@onready var _overlay_title: Label = $Root/SidePanel/Padding/Column/OverlayPanel/VBox/Title
@onready var _overlay_body: Label = $Root/SidePanel/Padding/Column/OverlayPanel/VBox/Body
@onready var _overlay_hint: Label = $Root/SidePanel/Padding/Column/OverlayPanel/VBox/Hint
@onready var _mute_button: Button = $Root/SidePanel/Padding/Column/Buttons/MuteButton


func _ready() -> void:
	$Root/SidePanel/Padding/Column/Buttons/RestartButton.pressed.connect(_on_restart_pressed)
	$Root/SidePanel/Padding/Column/Buttons/MuteButton.pressed.connect(_on_mute_pressed)
	$Root/SidePanel/Padding/Column/Buttons/FullscreenButton.pressed.connect(_on_fullscreen_pressed)


func bind_world(world: Node) -> void:
	_world = world
	if _world == null:
		return

	_world.connect("hud_state_changed", Callable(self, "_apply_hud"))
	_world.connect("overlay_state_changed", Callable(self, "_apply_overlay"))
	_apply_hud(_world.call("get_hud_state"))
	_apply_overlay(_world.call("get_overlay_state"))


func _apply_hud(payload: Dictionary) -> void:
	_score_label.text = "SCORE %07d" % int(payload.get("score", 0))
	_lives_label.text = "PADDLES x%d" % int(payload.get("lives", 0))

	var combo := int(payload.get("combo", 0))
	var balls := int(payload.get("balls", 0))
	var bricks_remaining := int(payload.get("bricks_remaining", 0))
	var status_parts := [
		"%d ball%s" % [balls, "" if balls == 1 else "s"],
		"%d bricks" % bricks_remaining
	]
	if combo > 0:
		status_parts.append("combo x%d" % (combo + 1))
	_status_label.text = "  •  ".join(status_parts)

	var powerups := payload.get("powerups", []) as Array
	var message := String(payload.get("message", ""))
	var ribbon_text := ""
	if not powerups.is_empty():
		ribbon_text = "Systems: %s" % " | ".join(powerups)
	elif not message.is_empty():
		ribbon_text = message
	_power_label.text = ribbon_text
	_power_label.visible = not ribbon_text.is_empty()
	_mute_button.text = "Unmute" if bool(payload.get("muted", false)) else "Mute"


func _apply_overlay(payload: Dictionary) -> void:
	var visible := bool(payload.get("visible", false))
	_overlay_panel.visible = visible
	if not visible:
		return

	var accent := payload.get("accent", Color.WHITE) as Color
	_overlay_title.text = String(payload.get("title", ""))
	_overlay_title.modulate = accent
	_overlay_body.text = String(payload.get("body", ""))
	_overlay_hint.text = String(payload.get("hint", ""))


func _on_restart_pressed() -> void:
	if _world != null and _world.has_method("restart_game"):
		_world.call("restart_game")


func _on_mute_pressed() -> void:
	if _world != null and _world.has_method("toggle_mute"):
		_world.call("toggle_mute")


func _on_fullscreen_pressed() -> void:
	var root := get_tree().get_first_node_in_group("template_root")
	if root != null and root.has_method("request_shell_fullscreen"):
		root.request_shell_fullscreen()
