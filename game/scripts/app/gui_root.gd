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
@onready var _center_overlay: Control = $Root/CenterOverlay
@onready var _center_title: Label = $Root/CenterOverlay/Centering/Popup/Padding/VBox/Title
@onready var _center_body: Label = $Root/CenterOverlay/Centering/Popup/Padding/VBox/Body
@onready var _center_showcase: VBoxContainer = $Root/CenterOverlay/Centering/Popup/Padding/VBox/Showcase
@onready var _center_showcase_items: HFlowContainer = $Root/CenterOverlay/Centering/Popup/Padding/VBox/Showcase/Items
@onready var _center_menu: VBoxContainer = $Root/CenterOverlay/Centering/Popup/Padding/VBox/Menu
@onready var _center_menu_items: HFlowContainer = $Root/CenterOverlay/Centering/Popup/Padding/VBox/Menu/Items
@onready var _center_hint: Label = $Root/CenterOverlay/Centering/Popup/Padding/VBox/Hint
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
	var level := int(payload.get("level", 1))
	var status_parts := [
		"stage %02d" % level,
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
	var placement := String(payload.get("placement", "side"))
	_overlay_panel.visible = visible and placement != "center"
	_center_overlay.visible = visible and placement == "center"
	if not visible:
		return

	var accent := payload.get("accent", Color.WHITE) as Color
	var title := String(payload.get("title", ""))
	var body := String(payload.get("body", ""))
	var hint := String(payload.get("hint", ""))
	_overlay_title.text = title
	_overlay_title.modulate = accent
	_overlay_body.text = body
	_overlay_hint.text = hint
	_center_title.text = title
	_center_title.modulate = accent
	_center_body.text = body
	_apply_center_showcase(payload.get("showcase_items", []) as Array)
	_apply_center_menu(payload.get("menu_items", []) as Array)
	_center_hint.text = hint


func _apply_center_showcase(items: Array) -> void:
	for child in _center_showcase_items.get_children():
		child.queue_free()

	_center_showcase.visible = not items.is_empty()
	if items.is_empty():
		return

	for item_variant in items:
		if not (item_variant is Dictionary):
			continue
		var item := item_variant as Dictionary
		_center_showcase_items.add_child(_build_showcase_card(item))


func _apply_center_menu(items: Array) -> void:
	for child in _center_menu_items.get_children():
		child.queue_free()

	_center_menu.visible = not items.is_empty()
	if items.is_empty():
		return

	for item_variant in items:
		if not (item_variant is Dictionary):
			continue
		var item := item_variant as Dictionary
		_center_menu_items.add_child(_build_menu_button(item))


func _build_showcase_card(item: Dictionary) -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(154.0, 180.0)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.0509804, 0.0745098, 0.12549, 0.92)
	panel_style.border_width_left = 1
	panel_style.border_width_top = 1
	panel_style.border_width_right = 1
	panel_style.border_width_bottom = 1
	panel_style.border_color = Color(0.756863, 0.901961, 1.0, 0.18)
	panel_style.corner_radius_top_left = 14
	panel_style.corner_radius_top_right = 14
	panel_style.corner_radius_bottom_right = 14
	panel_style.corner_radius_bottom_left = 14
	panel.add_theme_stylebox_override("panel", panel_style)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	panel.add_child(margin)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	margin.add_child(column)

	var texture_holder := CenterContainer.new()
	texture_holder.custom_minimum_size = Vector2(0.0, 84.0)
	column.add_child(texture_holder)

	var preview := TextureRect.new()
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.custom_minimum_size = Vector2(72.0, 72.0)
	preview.texture = load(String(item.get("texture_path", "")))
	preview.modulate = item.get("tint", Color.WHITE)
	texture_holder.add_child(preview)

	var title := Label.new()
	title.text = String(item.get("title", ""))
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", Color(0.929412, 0.976471, 1.0, 0.98))
	column.add_child(title)

	var summary := Label.new()
	summary.text = String(item.get("summary", ""))
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	summary.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	summary.size_flags_vertical = Control.SIZE_EXPAND_FILL
	summary.add_theme_font_size_override("font_size", 11)
	summary.add_theme_color_override("font_color", Color(0.760784, 0.909804, 1.0, 0.86))
	column.add_child(summary)

	return panel


func _build_menu_button(item: Dictionary) -> Control:
	var button := Button.new()
	button.custom_minimum_size = Vector2(136.0, 54.0)
	button.text = "%s\n%s" % [String(item.get("title", "")), String(item.get("subtitle", ""))]
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.add_theme_font_size_override("font_size", 12)
	if bool(item.get("is_latest", false)):
		button.modulate = Color(1.0, 0.94, 0.80, 1.0)
	button.pressed.connect(_on_menu_level_pressed.bind(int(item.get("index", 0))))
	return button


func _on_restart_pressed() -> void:
	if _world != null and _world.has_method("restart_game"):
		_world.call("restart_game")


func _on_menu_level_pressed(level_index: int) -> void:
	if _world != null and _world.has_method("start_unlocked_level"):
		_world.call("start_unlocked_level", level_index)


func _on_mute_pressed() -> void:
	if _world != null and _world.has_method("toggle_mute"):
		_world.call("toggle_mute")


func _on_fullscreen_pressed() -> void:
	var root := get_tree().get_first_node_in_group("template_root")
	if root != null and root.has_method("request_shell_fullscreen"):
		root.request_shell_fullscreen()
