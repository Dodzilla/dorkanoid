extends Node2D

signal hud_state_changed(payload: Dictionary)
signal overlay_state_changed(payload: Dictionary)

const DEFAULT_CANVAS := Vector2(1280.0, 720.0)
const BRICK_COLUMNS := 17
const BRICK_ROW_GAP := 2.0
const BRICK_COLUMN_GAP := 2.0
const BRICK_VERTICAL_FRACTION := 0.43
const MIN_BRICK_EDGE := 28.0
const MAX_BRICK_EDGE := 82.0
const HUD_PANEL_WIDTH := 220.0
const HUD_PANEL_GAP := 12.0
const BASE_LIVES := 3
const BASE_BALL_RADIUS := 6.5
const BASE_BALL_SPEED := 448.0
const SLOW_BALL_SPEED := 350.0
const MAX_BALL_SPEED := 686.0
const LASER_SPEED := 980.0
const POWERUP_FALL_SPEED := 210.0
const EFFECT_DURATION := {
	"expand": 20.0,
	"laser": 16.0,
	"break": 12.0,
	"slow": 12.0
}
const POWERUP_LABELS := {
	"expand": "E",
	"laser": "L",
	"break": "B",
	"disruption": "D",
	"slow": "S",
	"player": "P"
}
const POWERUP_NAMES := {
	"expand": "Wide Paddle",
	"laser": "Twin Laser",
	"break": "Breakthrough",
	"disruption": "Disruption",
	"slow": "Slow Pulse",
	"player": "Extra Life"
}
const POWERUP_COLORS := {
	"expand": Color("ffd166"),
	"laser": Color("ff4d6d"),
	"break": Color("f15bb5"),
	"disruption": Color("9b5de5"),
	"slow": Color("4cc9f0"),
	"player": Color("80ed99")
}
const LEVELS_PATH := "res://game/data/level_progression.json"
const SAVE_PATH := "user://progress.cfg"
const SAVE_SECTION := "campaign"
const SAVE_KEY_HIGHEST_UNLOCKED := "highest_unlocked_level"
const BLOCK_TUTORIALS := {
	"R": "Ruby Voltage slices cleanly and falls in one hit.",
	"A": "Amber Flare is a simple warm-toned breaker built for straight reads.",
	"V": "Violet Shard pushes angled crystal reads and sharper rebound lanes.",
	"C": "Cobalt Node has tighter paneling but still drops in one hit.",
	"P": "Plasma Bloom is loud, bright, and easy to track in crowded walls.",
	"T": "Teal Circuit keeps the face clean so speed changes stay readable.",
	"N": "Night Glass is darker and demands cleaner tracking under pressure.",
	"E": "Ember Core is a tougher hot block that survives two hits.",
	"S": "Steel Spine is armored and must be cracked twice.",
	"Q": "Quartz Shell is a two-hit shield block with a premium crystal face.",
	"I": "Ion Forge is a heavy three-hit anchor that stalls weak lanes.",
	"G": "Gold Relic is indestructible and locks the route in place."
}
const BLOCK_NAMES := {
	"R": "Ruby Voltage",
	"A": "Amber Flare",
	"V": "Violet Shard",
	"C": "Cobalt Node",
	"P": "Plasma Bloom",
	"T": "Teal Circuit",
	"N": "Night Glass",
	"E": "Ember Core",
	"S": "Steel Spine",
	"Q": "Quartz Shell",
	"I": "Ion Forge",
	"G": "Gold Relic"
}
const POWERUP_TUTORIALS := {
	"expand": "Wide Paddle stretches the catch surface and calms the lane.",
	"slow": "Slow Pulse drops the current ball speed and buys time.",
	"player": "Extra Life awards one more paddle.",
	"laser": "Twin Laser lets the primary input fire beams while active.",
	"break": "Breakthrough lets the ball keep driving through breakable blocks.",
	"disruption": "Disruption splits the run into a controlled multiball."
}
const ART_PATHS := {
	"background": "res://game/assets/art/gameplay_background.webp",
	"splash": "res://game/assets/art/splash_screen.webp",
	"paddle": "res://game/assets/art/paddle_core.png",
	"paddle_laser": "res://game/assets/art/paddle_laser.png",
	"ball": "res://game/assets/art/ball_orb.png",
	"block_amber_flare": "res://game/assets/art/block_amber_flare.png",
	"block_cobalt_node": "res://game/assets/art/block_cobalt_node.png",
	"block_ember_core": "res://game/assets/art/block_ember_core.png",
	"block_gold_relic": "res://game/assets/art/block_gold_relic.png",
	"block_ion_forge": "res://game/assets/art/block_ion_forge.png",
	"block_night_glass": "res://game/assets/art/block_night_glass.png",
	"block_plasma_bloom": "res://game/assets/art/block_plasma_bloom.png",
	"block_quartz_shell": "res://game/assets/art/block_quartz_shell.png",
	"block_ruby_voltage": "res://game/assets/art/block_ruby_voltage.png",
	"block_steel_spine": "res://game/assets/art/block_steel_spine.png",
	"block_teal_circuit": "res://game/assets/art/block_teal_circuit.png",
	"block_violet_shard": "res://game/assets/art/block_violet_shard.png",
	"brick_base": "res://game/assets/art/brick_prism.png",
	"brick_steel": "res://game/assets/art/brick_steel.png",
	"brick_gold": "res://game/assets/art/brick_gold.png",
	"powerup_capsule": "res://game/assets/art/powerup_capsule.png"
}
const AUDIO_PATHS := {
	"music": "res://game/assets/audio/neon_breaker_theme.mp3",
	"launch": "res://game/assets/audio/sfx_launch.wav",
	"wall": "res://game/assets/audio/sfx_wall_hit.wav",
	"paddle": "res://game/assets/audio/sfx_paddle_hit.wav",
	"brick_hit": "res://game/assets/audio/sfx_brick_hit.wav",
	"brick_break": "res://game/assets/audio/sfx_brick_break.wav",
	"spawn": "res://game/assets/audio/sfx_powerup_spawn.wav",
	"collect": "res://game/assets/audio/sfx_powerup_collect.wav",
	"laser": "res://game/assets/audio/sfx_laser.wav",
	"life_lost": "res://game/assets/audio/sfx_life_lost.wav",
	"level_clear": "res://game/assets/audio/sfx_level_clear.wav",
	"game_over": "res://game/assets/audio/sfx_game_over.wav"
}
const BRICK_STYLES := {
	"R": {"kind": "normal", "hp": 1, "score": 110, "tint": Color("d7263d"), "texture": "block_ruby_voltage"},
	"A": {"kind": "normal", "hp": 1, "score": 125, "tint": Color("ffca3a"), "texture": "block_amber_flare"},
	"V": {"kind": "normal", "hp": 1, "score": 140, "tint": Color("9d4edd"), "texture": "block_violet_shard"},
	"C": {"kind": "normal", "hp": 1, "score": 155, "tint": Color("3a86ff"), "texture": "block_cobalt_node"},
	"P": {"kind": "normal", "hp": 1, "score": 170, "tint": Color("f15bb5"), "texture": "block_plasma_bloom"},
	"T": {"kind": "normal", "hp": 1, "score": 185, "tint": Color("00bbf9"), "texture": "block_teal_circuit"},
	"N": {"kind": "normal", "hp": 1, "score": 200, "tint": Color("4361ee"), "texture": "block_night_glass"},
	"S": {"kind": "steel", "hp": 2, "score": 230, "tint": Color("d9e2ec"), "texture": "block_steel_spine"},
	"Q": {"kind": "steel", "hp": 2, "score": 250, "tint": Color("e0fbfc"), "texture": "block_quartz_shell"},
	"I": {"kind": "steel", "hp": 3, "score": 285, "tint": Color("8ecae6"), "texture": "block_ion_forge"},
	"E": {"kind": "normal", "hp": 2, "score": 240, "tint": Color("fb5607"), "texture": "block_ember_core"},
	"G": {"kind": "gold", "hp": 999, "score": 0, "tint": Color("f7b32b"), "texture": "block_gold_relic"}
}


class BallState:
	var position := Vector2.ZERO
	var velocity := Vector2.ZERO
	var radius := BASE_BALL_RADIUS
	var attached := true
	var attach_offset := Vector2.ZERO
	var trail: Array = []

	func _init(start_position: Vector2, start_radius: float = BASE_BALL_RADIUS) -> void:
		position = start_position
		radius = start_radius
		trail = []


class BrickState:
	var row := 0
	var col := 0
	var kind := "normal"
	var hp := 1
	var score := 100
	var tint := Color.WHITE
	var texture_key := "brick_base"
	var rect := Rect2()
	var alive := true
	var powerup := ""
	var flash := 0.0


class PowerupState:
	var type := ""
	var position := Vector2.ZERO
	var velocity := Vector2(0.0, 210.0)
	var spin := 0.0


class LaserState:
	var position := Vector2.ZERO
	var velocity := Vector2(0.0, -980.0)


class SparkState:
	var position := Vector2.ZERO
	var velocity := Vector2.ZERO
	var color := Color.WHITE
	var radius := 4.0
	var life := 0.55


var _viewport_size := Vector2.ZERO
var _arena_rect := Rect2()
var _brick_size := Vector2(70.0, 30.0)
var _base_paddle_size := Vector2(210.0, 28.0)
var _paddle_size := Vector2(210.0, 28.0)
var _paddle_position := Vector2.ZERO
var _paddle_velocity := Vector2.ZERO
var _mouse_x := 640.0
var _mouse_position := DEFAULT_CANVAS * 0.5
var _use_mouse_control := false
var _phase := "splash"
var _paused := false
var _score := 0
var _lives := BASE_LIVES
var _remaining_breakables := 0
var _combo_chain := 0
var _time := 0.0
var _laser_cooldown := 0.0
var _shake := 0.0
var _announcement_text := ""
var _announcement_time := 0.0
var _primary_action_pressed := false
var _audio_muted := false
var _textures: Dictionary = {}
var _texture_regions: Dictionary = {}
var _audio_streams: Dictionary = {}
var _audio_players: Dictionary = {}
var _balls: Array = []
var _bricks: Array = []
var _powerups: Array = []
var _lasers: Array = []
var _sparks: Array = []
var _rain_streaks: Array = []
var _level_definitions: Array = []
var _current_level: Dictionary = {}
var _current_level_index := 0
var _current_level_columns := 8
var _current_level_rows := 4
var _highest_unlocked_level := 0
var _effect_timers := {
	"expand": 0.0,
	"laser": 0.0,
	"break": 0.0,
	"slow": 0.0
}


func _ready() -> void:
	add_to_group("brick_breaker_world")
	randomize()
	_load_campaign()
	_load_progress()
	_refresh_viewport(Rect2(Vector2.ZERO, DEFAULT_CANVAS))
	_load_media()
	_setup_audio()
	_build_rain_field()
	_enter_splash()
	hud_state_changed.emit(get_hud_state())
	overlay_state_changed.emit(get_overlay_state())


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_use_mouse_control = true
		_mouse_x = event.position.x
		_mouse_position = event.position
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_use_mouse_control = true
		_mouse_x = event.position.x
		_mouse_position = event.position
		_primary_action_pressed = true
	elif event.is_action_pressed("ui_accept"):
		_primary_action_pressed = true
	elif event.is_action_pressed("ui_cancel"):
		_toggle_pause()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R:
			restart_game()
		elif event.keycode == KEY_M:
			toggle_mute()


func _physics_process(delta: float) -> void:
	_time += delta
	_update_viewport_if_needed()
	_update_shake(delta)
	_update_sparks(delta)
	_update_rain(delta)
	_update_announcements(delta)

	if _phase == "splash":
		if _consume_primary_action():
			start_unlocked_level(_highest_unlocked_level)
		_emit_hud()
		queue_redraw()
		return

	if _phase == "level_intro":
		if _consume_primary_action():
			_start_level_serve()
		_emit_hud()
		queue_redraw()
		return

	if _phase in ["campaign_complete", "game_over"]:
		if _consume_primary_action():
			return_to_splash()
		_emit_hud()
		queue_redraw()
		return

	if _paused:
		_emit_hud()
		queue_redraw()
		return

	_update_paddle(delta)
	_update_effects(delta)
	_update_powerups(delta)
	_update_lasers(delta)
	_update_balls(delta)
	_laser_cooldown = maxf(0.0, _laser_cooldown - delta)

	var primary_pressed := _consume_primary_action()
	if primary_pressed:
		if _phase == "serve":
			_launch_attached_balls()
		elif _phase == "playing" and _effect_timers["laser"] > 0.0:
			_fire_lasers()
		elif _phase in ["campaign_complete", "game_over"]:
			return_to_splash()

	if _phase == "playing" and _balls.is_empty():
		_handle_life_lost()

	_emit_hud()
	queue_redraw()


func _draw() -> void:
	var shake_offset := _current_shake_offset()
	var full_rect := Rect2(Vector2.ZERO, _viewport_size)
	var splash := _textures.get("splash", null) as Texture2D
	var background := _textures.get("background", null) as Texture2D

	if _phase == "splash" and splash != null:
		draw_texture_rect(splash, full_rect, false)
	elif background != null:
		draw_texture_rect(background, full_rect, false)
	else:
		draw_rect(full_rect, Color("08111d"), true)
		_draw_fallback_backdrop(shake_offset)

	_draw_rain(shake_offset)
	_draw_arena_frame(shake_offset)
	_draw_bricks(shake_offset)
	_draw_paddle(shake_offset)
	_draw_balls(shake_offset)
	_draw_lasers(shake_offset)
	_draw_powerups(shake_offset)
	_draw_sparks(shake_offset)


func restart_game() -> void:
	start_unlocked_level(0)


func start_unlocked_level(level_index: int) -> void:
	_score = 0
	_lives = BASE_LIVES
	_combo_chain = 0
	_lasers.clear()
	_powerups.clear()
	_sparks.clear()
	_balls.clear()
	_clear_effects()
	_current_level_index = 0
	_paused = false
	_start_music()
	_stage_level(clampi(level_index, 0, _highest_unlocked_level))


func return_to_splash() -> void:
	_phase = "splash"
	_paused = false
	_emit_overlay()
	_emit_hud()


func toggle_mute() -> void:
	_audio_muted = not _audio_muted
	AudioService.set_master_muted(_audio_muted)
	_announcement("Audio %s" % ("muted" if _audio_muted else "live"), 1.4)
	_emit_hud()


func get_hud_state() -> Dictionary:
	return {
		"score": _score,
		"lives": _lives,
		"balls": _balls.size(),
		"bricks_remaining": _remaining_breakables,
		"combo": _combo_chain,
		"level": _current_level_index + 1,
		"level_name": _current_level_name(),
		"powerups": _active_powerup_strings(),
		"message": _announcement_text,
		"muted": _audio_muted
	}


func get_overlay_state() -> Dictionary:
	var accent := Color("6cf0ff")
	var title := ""
	var body := ""
	var hint := ""
	var visible := false
	var placement := "side"

	if _paused:
		return {
			"visible": true,
			"title": "Paused",
			"body": "Neon rain keeps falling while the game clock is frozen.",
			"hint": "Press Esc to resume or R to restart the run.",
			"accent": Color("ffd166"),
			"placement": "side"
		}

	match _phase:
		"splash":
			visible = true
			title = "Dorkanoid"
			body = "A glossy late-night brick breaker built for the web and tuned around a neon rain alley mood. Choose any unlocked stage to jump back in."
			hint = "Press Space to continue from your highest unlocked stage, or choose a stage below."
			accent = Color("7bdff2")
			placement = "center"
		"level_intro":
			visible = true
			title = _current_level_name()
			body = _level_intro_body()
			hint = "Press Space or click to continue. The next prompt returns you to the serve state."
			accent = Color("ffd166")
			placement = "center"
		"serve":
			visible = true
			title = "Prime The Shot"
			body = "Stage %d is live. The paddle is charged, the ball is magnet-locked, and %d breakable blocks are waiting." % [_current_level_index + 1, _remaining_breakables]
			hint = "Space or click launches. While laser mode is active, the same input fires twin beams."
			accent = Color("f15bb5")
		"campaign_complete":
			visible = true
			title = "Campaign Clear"
			body = "Every sector in the square-block campaign is down. You cleared the full progression wall."
			hint = "Press Space or click to return to the stage select menu. Press R to restart from Level 1."
			accent = Color("80ed99")
			placement = "center"
		"game_over":
			visible = true
			title = "System Down"
			body = "You ran out of paddles on stage %d before the alley surrendered." % (_current_level_index + 1)
			hint = "Press Space or click to return to the stage select menu. Press R to restart from Level 1."
			accent = Color("ff595e")
			placement = "center"

	return {
		"visible": visible,
		"title": title,
		"body": body,
		"hint": hint,
		"accent": accent,
		"placement": placement,
		"showcase_items": _level_intro_showcase_items() if _phase == "level_intro" else [],
		"menu_items": _splash_menu_items() if _phase == "splash" else []
	}


func _emit_hud() -> void:
	hud_state_changed.emit(get_hud_state())


func _emit_overlay() -> void:
	overlay_state_changed.emit(get_overlay_state())


func _load_campaign() -> void:
	_level_definitions.clear()
	if not FileAccess.file_exists(LEVELS_PATH):
		push_error("Missing campaign data: %s" % LEVELS_PATH)
		return

	var payload: Variant = JSON.parse_string(FileAccess.get_file_as_string(LEVELS_PATH))
	if not (payload is Dictionary):
		push_error("Invalid campaign JSON in %s" % LEVELS_PATH)
		return

	var levels_variant: Variant = payload.get("levels", [])
	if levels_variant is Array:
		_level_definitions = levels_variant
	if _level_definitions.is_empty():
		push_error("Campaign data did not contain any levels.")
		return

	_set_current_level(0)


func _load_progress() -> void:
	var config := ConfigFile.new()
	var error := config.load(SAVE_PATH)
	if error != OK:
		_highest_unlocked_level = 0
		return
	_highest_unlocked_level = clampi(int(config.get_value(SAVE_SECTION, SAVE_KEY_HIGHEST_UNLOCKED, 0)), 0, max(0, _level_definitions.size() - 1))


func _save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value(SAVE_SECTION, SAVE_KEY_HIGHEST_UNLOCKED, _highest_unlocked_level)
	config.save(SAVE_PATH)


func _unlock_level(level_index: int) -> void:
	var normalized_level := clampi(level_index, 0, max(0, _level_definitions.size() - 1))
	if normalized_level <= _highest_unlocked_level:
		return
	_highest_unlocked_level = normalized_level
	_save_progress()
	if _phase == "splash":
		_emit_overlay()


func _set_current_level(level_index: int) -> void:
	if _level_definitions.is_empty():
		_current_level = {}
		_current_level_index = 0
		_current_level_columns = BRICK_COLUMNS
		_current_level_rows = 1
		return

	_current_level_index = clampi(level_index, 0, _level_definitions.size() - 1)
	_current_level = _level_definitions[_current_level_index] as Dictionary
	var patterns := _current_level.get("patterns", []) as Array
	_current_level_columns = max(1, int(_current_level.get("columns", BRICK_COLUMNS)))
	_current_level_rows = max(1, patterns.size())


func _stage_level(level_index: int) -> void:
	_set_current_level(level_index)
	_unlock_level(level_index)
	_clear_effects()
	_powerups.clear()
	_lasers.clear()
	_sparks.clear()
	_balls.clear()
	_combo_chain = 0
	_laser_cooldown = 0.0
	_paused = false
	_refresh_viewport(Rect2(Vector2.ZERO, _viewport_size if _viewport_size != Vector2.ZERO else DEFAULT_CANVAS))
	_build_level()
	_reset_paddle()
	_spawn_ball(true)
	_phase = "level_intro"
	_announcement("Stage %d briefing ready." % (_current_level_index + 1), 2.2)
	_emit_overlay()
	_emit_hud()


func _start_level_serve() -> void:
	_phase = "serve"
	_snap_attached_balls_to_paddle()
	_announcement("Stage %d armed. Launch when ready." % (_current_level_index + 1), 2.0)
	_emit_overlay()


func _advance_to_next_level() -> void:
	var next_level_index := _current_level_index + 1
	_play_sfx("level_clear")
	if next_level_index >= _level_definitions.size():
		_phase = "campaign_complete"
		_announcement("All sectors cleared. The alley is yours.", 3.2)
		_emit_overlay()
		return

	_announcement("Stage %d cleared. Next sector opening." % (_current_level_index + 1), 2.8)
	_stage_level(next_level_index)


func _splash_menu_items() -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	for level_index in range(min(_level_definitions.size(), _highest_unlocked_level + 1)):
		var level := _level_definitions[level_index] as Dictionary
		items.append({
			"index": level_index,
			"title": "Stage %02d" % (level_index + 1),
			"subtitle": String(level.get("name", "Level %d" % (level_index + 1))),
			"is_latest": level_index == _highest_unlocked_level
		})
	return items


func _current_level_patterns() -> Array:
	return _current_level.get("patterns", []) as Array


func _current_level_drops() -> Dictionary:
	return _current_level.get("drops", {}) as Dictionary


func _current_level_drop_pool() -> Array:
	return _current_level.get("random_powerups", []) as Array


func _current_level_drop_chance() -> float:
	return float(_current_level.get("drop_chance", 0.10))


func _current_level_speed_bonus() -> float:
	return float(_current_level.get("speed_bonus", 0.0))


func _current_level_name() -> String:
	return String(_current_level.get("name", "Level %d" % (_current_level_index + 1)))


func _level_intro_body() -> String:
	var sections: Array[String] = []
	var intro_text := String(_current_level.get("intro", ""))
	if intro_text != "":
		sections.append(intro_text)

	var new_blocks := _current_level.get("new_blocks", []) as Array
	if not new_blocks.is_empty():
		var lines: Array[String] = ["New blocks:"]
		for symbol_variant in new_blocks:
			var symbol := String(symbol_variant)
			lines.append("• %s" % BLOCK_TUTORIALS.get(symbol, symbol))
		sections.append("\n".join(lines))

	var new_powerups := _current_level.get("new_powerups", []) as Array
	if not new_powerups.is_empty():
		var lines: Array[String] = ["New power drops:"]
		for power_variant in new_powerups:
			var powerup := String(power_variant)
			lines.append("• %s" % POWERUP_TUTORIALS.get(powerup, POWERUP_NAMES.get(powerup, powerup)))
		sections.append("\n".join(lines))

	var active_drops := _active_stage_drop_names()
	if not active_drops.is_empty():
		sections.append("Active drops this stage: %s." % ", ".join(active_drops))

	return "\n\n".join(sections)


func _level_intro_showcase_items() -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	var new_blocks := _current_level.get("new_blocks", []) as Array
	for symbol_variant in new_blocks:
		var symbol := String(symbol_variant)
		var style := BRICK_STYLES.get(symbol, {}) as Dictionary
		var texture_key := String(style.get("texture", "brick_base"))
		items.append({
			"kind": "block",
			"title": String(BLOCK_NAMES.get(symbol, symbol)),
			"summary": String(BLOCK_TUTORIALS.get(symbol, symbol)),
			"texture_path": String(ART_PATHS.get(texture_key, ART_PATHS["brick_base"])),
			"tint": style.get("tint", Color.WHITE)
		})

	var new_powerups := _current_level.get("new_powerups", []) as Array
	for power_variant in new_powerups:
		var powerup := String(power_variant)
		items.append({
			"kind": "powerup",
			"title": String(POWERUP_NAMES.get(powerup, powerup.capitalize())),
			"summary": String(POWERUP_TUTORIALS.get(powerup, powerup)),
			"texture_path": String(ART_PATHS["powerup_capsule"]),
			"tint": POWERUP_COLORS.get(powerup, Color.WHITE),
			"badge": String(POWERUP_LABELS.get(powerup, "?"))
		})

	return items


func _active_stage_drop_names() -> Array[String]:
	var names: Array[String] = []
	var seen: Dictionary = {}
	for drop_variant in _current_level_drop_pool():
		var powerup := String(drop_variant)
		if seen.has(powerup):
			continue
		seen[powerup] = true
		names.append(String(POWERUP_NAMES.get(powerup, powerup.capitalize())))
	for powerup_variant in _current_level_drops().values():
		var powerup := String(powerup_variant)
		if seen.has(powerup):
			continue
		seen[powerup] = true
		names.append(String(POWERUP_NAMES.get(powerup, powerup.capitalize())))
	return names


func _enter_splash() -> void:
	_phase = "splash"
	_paused = false
	_stop_music()
	_balls.clear()
	_lasers.clear()
	_powerups.clear()
	_sparks.clear()
	_set_current_level(0)
	_refresh_viewport(Rect2(Vector2.ZERO, _viewport_size if _viewport_size != Vector2.ZERO else DEFAULT_CANVAS))
	_build_level()
	_reset_paddle()
	_spawn_ball(true)
	_emit_overlay()


func _build_level() -> void:
	_bricks.clear()
	_remaining_breakables = 0
	var level_patterns := _current_level_patterns()
	var level_drops := _current_level_drops()

	for row in range(level_patterns.size()):
		var row_pattern := String(level_patterns[row])
		for col in range(row_pattern.length()):
			var symbol := row_pattern.substr(col, 1)
			if symbol == ".":
				continue

			var style: Dictionary = BRICK_STYLES.get(symbol, BRICK_STYLES["R"])
			var brick: BrickState = BrickState.new()
			brick.row = row
			brick.col = col
			brick.kind = String(style.get("kind", "normal"))
			brick.hp = int(style.get("hp", 1))
			brick.score = int(style.get("score", 100))
			brick.tint = style.get("tint", Color.WHITE)
			brick.texture_key = String(style.get("texture", "brick_base"))
			brick.powerup = String(level_drops.get("%d:%d" % [row, col], ""))
			if brick.kind != "gold":
				_remaining_breakables += 1
			_bricks.append(brick)

	_layout_bricks()


func _layout_bricks() -> void:
	var total_width := _current_level_columns * _brick_size.x + (_current_level_columns - 1) * BRICK_COLUMN_GAP
	var start_x := _arena_rect.position.x + (_arena_rect.size.x - total_width) * 0.5
	var start_y := _arena_rect.position.y + clampf(_viewport_size.y * 0.003, 1.0, 4.0)

	for brick in _bricks:
		brick.rect = Rect2(
			Vector2(
				start_x + brick.col * (_brick_size.x + BRICK_COLUMN_GAP),
				start_y + brick.row * (_brick_size.y + BRICK_ROW_GAP)
			),
			_brick_size
		)


func _spawn_ball(attached: bool) -> void:
	var ball := BallState.new(_paddle_position - Vector2(0.0, _paddle_size.y * 0.95))
	ball.attached = attached
	ball.attach_offset = Vector2.ZERO
	ball.trail = []
	if attached:
		ball.position = _attached_ball_position(ball.attach_offset)
		ball.velocity = Vector2.ZERO
	else:
		ball.velocity = Vector2(0.0, -_ball_target_speed()).rotated(randf_range(-0.24, 0.24))
	_balls = [ball]


func _snap_attached_balls_to_paddle() -> void:
	for ball in _balls:
		if not ball.attached:
			continue
		ball.position = _attached_ball_position(ball.attach_offset)
		ball.velocity = Vector2.ZERO
		ball.trail = [ball.position]


func _update_paddle(delta: float) -> void:
	var input_axis := Input.get_axis("ui_left", "ui_right")
	var paddle_speed := _arena_rect.size.x * 1.1
	var target_x := _paddle_position.x

	if absf(input_axis) > 0.01:
		target_x += input_axis * paddle_speed * delta
		_use_mouse_control = false
	elif _use_mouse_control:
		target_x = _mouse_x

	var half_width := _paddle_size.x * 0.5
	target_x = clampf(target_x, _arena_rect.position.x + half_width, _arena_rect.end.x - half_width)
	var previous_x := _paddle_position.x
	_paddle_position.x = lerpf(_paddle_position.x, target_x, minf(1.0, delta * 18.0))
	_paddle_position.y = _paddle_rest_y()
	_paddle_velocity = Vector2((_paddle_position.x - previous_x) / maxf(delta, 0.001), 0.0)

	for ball in _balls:
		if ball.attached:
			ball.position = _attached_ball_position(ball.attach_offset)


func _update_effects(delta: float) -> void:
	for effect_name in _effect_timers.keys():
		_effect_timers[effect_name] = maxf(0.0, float(_effect_timers[effect_name]) - delta)

	var width_multiplier := 1.42 if _effect_timers["expand"] > 0.0 else 1.0
	_paddle_size = Vector2(
		lerpf(_paddle_size.x, _base_paddle_size.x * width_multiplier, minf(1.0, delta * 8.0)),
		_base_paddle_size.y
	)

	for brick in _bricks:
		brick.flash = maxf(0.0, brick.flash - delta * 5.0)


func _update_powerups(delta: float) -> void:
	var paddle_rect := _paddle_rect()
	var survivors: Array = []

	for powerup in _powerups:
		powerup.position += powerup.velocity * delta
		powerup.spin += delta * 3.1

		if paddle_rect.grow(12.0).has_point(powerup.position):
			_apply_powerup(powerup.type)
			continue
		if powerup.position.y > _viewport_size.y + 64.0:
			continue
		survivors.append(powerup)

	_powerups = survivors


func _update_lasers(delta: float) -> void:
	if _lasers.is_empty():
		return

	var survivors: Array = []
	for laser in _lasers:
		laser.position += laser.velocity * delta
		var should_keep: bool = laser.position.y > _arena_rect.position.y - 80.0
		if should_keep:
			for brick in _bricks:
				if not brick.alive or not brick.rect.has_point(laser.position):
					continue
				_damage_brick(brick, true)
				should_keep = false
				break
		if should_keep:
			survivors.append(laser)

	_lasers = survivors


func _update_balls(delta: float) -> void:
	var survivors: Array = []

	for ball in _balls:
		if ball.attached:
			ball.position = _attached_ball_position(ball.attach_offset)
			ball.trail = [ball.position]
			survivors.append(ball)
			continue

		var step_count: int = clampi(int(ceil(ball.velocity.length() * delta / maxf(12.0, ball.radius))), 1, 8)
		var step_delta: float = delta / float(step_count)
		var active: bool = true

		for _step in range(step_count):
			ball.position += ball.velocity * step_delta
			_push_ball_trail(ball)
			_handle_wall_collision(ball)
			if _handle_paddle_collision(ball):
				_combo_chain = 0
			_handle_brick_collision(ball)
			_adjust_ball_speed(ball, step_delta)

			if ball.position.y - ball.radius > _viewport_size.y + 80.0:
				active = false
				break

		if active:
			survivors.append(ball)

	_balls = survivors

	if _phase == "serve":
		for ball in _balls:
			if not ball.attached:
				_phase = "playing"
				_emit_overlay()
				break


func _launch_attached_balls() -> void:
	if _balls.is_empty():
		return

	for ball in _balls:
		if not ball.attached:
			continue
		var aim_target := _mouse_position
		aim_target.x = clampf(aim_target.x, _arena_rect.position.x + 12.0, _arena_rect.end.x - 12.0)
		aim_target.y = clampf(aim_target.y, _arena_rect.position.y + 12.0, ball.position.y - 24.0)
		var direction: Vector2 = (aim_target - ball.position).normalized()
		if direction == Vector2.ZERO or direction.y >= -0.08:
			direction = Vector2(0.0, -1.0)
		ball.attached = false
		ball.velocity = direction * _ball_target_speed()
		ball.trail.clear()

	_phase = "playing"
	_play_sfx("launch")
	_emit_overlay()


func _fire_lasers() -> void:
	if _effect_timers["laser"] <= 0.0 or _laser_cooldown > 0.0:
		return

	var offsets := [-_paddle_size.x * 0.34, _paddle_size.x * 0.34]
	for offset_x in offsets:
		var beam := LaserState.new()
		beam.position = _paddle_position + Vector2(offset_x, -_paddle_size.y * 0.65)
		_lasers.append(beam)

	_laser_cooldown = 0.24
	_play_sfx("laser")


func _handle_wall_collision(ball: BallState) -> void:
	var hit_wall: bool = false
	if ball.position.x - ball.radius <= _arena_rect.position.x:
		ball.position.x = _arena_rect.position.x + ball.radius + 1.0
		ball.velocity.x = absf(ball.velocity.x)
		hit_wall = true
	elif ball.position.x + ball.radius >= _arena_rect.end.x:
		ball.position.x = _arena_rect.end.x - ball.radius - 1.0
		ball.velocity.x = -absf(ball.velocity.x)
		hit_wall = true

	if ball.position.y - ball.radius <= _arena_rect.position.y:
		ball.position.y = _arena_rect.position.y + ball.radius + 1.0
		ball.velocity.y = absf(ball.velocity.y)
		hit_wall = true

	if hit_wall:
		_play_sfx("wall")


func _handle_paddle_collision(ball: BallState) -> bool:
	if ball.velocity.y <= 0.0:
		return false

	var paddle_rect: Rect2 = _paddle_rect()
	if not _circle_intersects_rect(ball.position, ball.radius, paddle_rect):
		return false

	var hit_offset: float = clampf((ball.position.x - _paddle_position.x) / maxf(1.0, _paddle_size.x * 0.5), -1.0, 1.0)
	var influence: float = clampf(_paddle_velocity.x / maxf(1.0, _arena_rect.size.x), -0.24, 0.24)
	var direction: Vector2 = Vector2(hit_offset * 0.88 + influence, -1.0).normalized()
	ball.velocity = direction * maxf(ball.velocity.length(), _ball_target_speed())
	ball.position.y = paddle_rect.position.y - ball.radius - 1.0
	_play_sfx("paddle")
	_spawn_sparks(ball.position, Color("7bdff2"), 6)
	return true


func _handle_brick_collision(ball: BallState) -> void:
	for brick in _bricks:
		if not brick.alive or not _circle_intersects_rect(ball.position, ball.radius, brick.rect):
			continue

		var normal: Vector2 = _collision_normal(ball.position, brick.rect)
		var should_reflect: bool = brick.kind == "gold" or _effect_timers["break"] <= 0.0
		_damage_brick(brick, false)

		if should_reflect and normal != Vector2.ZERO:
			ball.velocity = ball.velocity.bounce(normal)
		else:
			ball.position += ball.velocity.normalized() * 4.0
		return


func _damage_brick(brick: BrickState, from_laser: bool) -> void:
	if brick.kind == "gold":
		brick.flash = 1.0
		_spawn_sparks(brick.rect.get_center(), Color("f7b32b"), 8)
		_play_sfx("wall")
		return

	brick.hp -= 1
	brick.flash = 1.0
	_shake = minf(16.0, _shake + 4.0)

	if brick.hp > 0:
		_spawn_sparks(brick.rect.get_center(), brick.tint, 6)
		_play_sfx("brick_hit")
		return

	brick.alive = false
	_remaining_breakables = max(0, _remaining_breakables - 1)
	var combo_multiplier: float = 1.0 + minf(2.25, _combo_chain * 0.18)
	_score += int(round(brick.score * combo_multiplier))
	if not from_laser:
		_combo_chain += 1
	_spawn_sparks(brick.rect.get_center(), brick.tint, 14)
	_play_sfx("brick_break")

	if brick.powerup != "":
		_spawn_powerup(brick.powerup, brick.rect.get_center())
	elif randf() < _current_level_drop_chance():
		_spawn_powerup(_random_powerup(), brick.rect.get_center())

	if _remaining_breakables <= 0:
		_advance_to_next_level()


func _spawn_powerup(powerup_type: String, at_position: Vector2) -> void:
	var powerup := PowerupState.new()
	powerup.type = powerup_type
	powerup.position = at_position
	_powerups.append(powerup)
	_spawn_sparks(at_position, POWERUP_COLORS.get(powerup_type, Color.WHITE), 6)
	_play_sfx("spawn")


func _apply_powerup(powerup_type: String) -> void:
	match powerup_type:
		"player":
			_lives += 1
		"disruption":
			_spawn_multiball()
		_:
			_effect_timers[powerup_type] = EFFECT_DURATION.get(powerup_type, 12.0)

	if powerup_type == "slow":
		for ball in _balls:
			if not ball.attached and ball.velocity.length() > 0.0:
				ball.velocity = ball.velocity.normalized() * SLOW_BALL_SPEED

	_announcement("%s online." % POWERUP_NAMES.get(powerup_type, powerup_type.capitalize()))
	_play_sfx("collect")


func _spawn_multiball() -> void:
	var source_ball: BallState = _balls[0] as BallState if not _balls.is_empty() else null
	if source_ball == null:
		return

	var spawned: int = 0
	for angle in [-0.35, 0.35]:
		if _balls.size() >= 3:
			break
		var clone: BallState = BallState.new(source_ball.position, source_ball.radius)
		clone.attached = false
		var base_velocity: Vector2 = source_ball.velocity
		if base_velocity.length() < 0.1:
			base_velocity = Vector2(0.0, -_ball_target_speed())
		clone.velocity = base_velocity.rotated(angle)
		clone.trail = []
		_balls.append(clone)
		spawned += 1

	if spawned > 0:
		_spawn_sparks(source_ball.position, Color("f15bb5"), 12)


func _handle_life_lost() -> void:
	_lives -= 1
	_play_sfx("life_lost")
	_clear_effects()
	_powerups.clear()
	_lasers.clear()
	_combo_chain = 0

	if _lives <= 0:
		_phase = "game_over"
		_announcement("No paddles remaining.")
		_play_sfx("game_over")
		_emit_overlay()
		return

	_phase = "serve"
	_reset_paddle()
	_spawn_ball(true)
	_announcement("Paddle lost. Relaunch and recover.")
	_emit_overlay()


func _clear_effects() -> void:
	for effect_name in _effect_timers.keys():
		_effect_timers[effect_name] = 0.0
	_paddle_size = _base_paddle_size


func _reset_paddle() -> void:
	_paddle_position = Vector2(_arena_rect.get_center().x, _paddle_rest_y())
	_mouse_x = _paddle_position.x
	_mouse_position = Vector2(_paddle_position.x, _paddle_position.y - 180.0)
	_paddle_velocity = Vector2.ZERO
	_snap_attached_balls_to_paddle()


func _attached_ball_position(offset: Vector2) -> Vector2:
	return _paddle_position + Vector2(offset.x, -_paddle_size.y * 0.7 - BASE_BALL_RADIUS - 2.0)


func _paddle_rest_y() -> float:
	return _arena_rect.end.y - _paddle_size.y * 0.82


func _adjust_ball_speed(ball: BallState, delta: float) -> void:
	if ball.velocity.length() < 0.1:
		return
	var target_speed: float = _ball_target_speed()
	var next_speed: float = move_toward(ball.velocity.length(), target_speed, delta * 220.0)
	ball.velocity = ball.velocity.normalized() * clampf(next_speed, SLOW_BALL_SPEED, MAX_BALL_SPEED)


func _ball_target_speed() -> float:
	var target := SLOW_BALL_SPEED if _effect_timers["slow"] > 0.0 else BASE_BALL_SPEED
	target += _current_level_speed_bonus()
	target += minf(150.0, float((_score / 500)) * 6.0)
	if _effect_timers["break"] > 0.0:
		target += 70.0
	return clampf(target, SLOW_BALL_SPEED, MAX_BALL_SPEED)


func _push_ball_trail(ball: BallState) -> void:
	ball.trail.append(ball.position)
	if ball.trail.size() > 10:
		ball.trail = ball.trail.slice(ball.trail.size() - 10, ball.trail.size())


func _active_powerup_strings() -> Array[String]:
	var effects: Array[String] = []
	for effect_name in _effect_timers.keys():
		var remaining := float(_effect_timers[effect_name])
		if remaining > 0.0:
			effects.append("%s %ds" % [POWERUP_LABELS.get(effect_name, "?"), int(ceil(remaining))])
	return effects


func _random_powerup() -> String:
	var pool := _current_level_drop_pool()
	if pool.is_empty():
		pool = ["expand"]
	return String(pool[randi_range(0, pool.size() - 1)])


func _announcement(message: String, duration: float = 2.4) -> void:
	_announcement_text = message
	_announcement_time = duration


func _update_announcements(delta: float) -> void:
	if _announcement_time <= 0.0:
		return
	_announcement_time = maxf(0.0, _announcement_time - delta)
	if _announcement_time <= 0.0:
		_announcement_text = ""


func _update_shake(delta: float) -> void:
	_shake = maxf(0.0, _shake - delta * 18.0)


func _current_shake_offset() -> Vector2:
	if _shake <= 0.0:
		return Vector2.ZERO
	return Vector2(randf_range(-_shake, _shake), randf_range(-_shake, _shake))


func _play_sfx(name: String) -> void:
	var player := _audio_players.get(name, null) as AudioStreamPlayer
	if player == null or player.stream == null:
		return
	player.pitch_scale = randf_range(0.96, 1.04)
	player.play()


func _setup_audio() -> void:
	for key in AUDIO_PATHS.keys():
		var player := AudioStreamPlayer.new()
		player.name = "Audio_%s" % key
		player.stream = _audio_streams.get(key, null)
		player.bus = "Master"
		player.volume_db = -9.0 if key == "music" else -3.0
		add_child(player)
		_audio_players[key] = player

		var stream := player.stream
		if key == "music" and stream is AudioStreamOggVorbis:
			stream.loop = true


func _start_music() -> void:
	var music_player := _audio_players.get("music", null) as AudioStreamPlayer
	if music_player != null and music_player.stream != null and not music_player.playing:
		music_player.play()


func _stop_music() -> void:
	var music_player := _audio_players.get("music", null) as AudioStreamPlayer
	if music_player != null and music_player.playing:
		music_player.stop()


func _load_media() -> void:
	for key in ART_PATHS.keys():
		var texture := _load_texture(ART_PATHS[key])
		_textures[key] = texture
		_texture_regions[key] = _texture_region(texture)
	for key in AUDIO_PATHS.keys():
		_audio_streams[key] = _load_audio(AUDIO_PATHS[key])


func _load_texture(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


func _load_audio(path: String) -> AudioStream:
	if ResourceLoader.exists(path):
		return load(path) as AudioStream
	return null


func _texture_region(texture: Texture2D) -> Rect2:
	if texture == null:
		return Rect2()

	var image := texture.get_image()
	if image == null:
		return Rect2(Vector2.ZERO, texture.get_size())

	var used := image.get_used_rect()
	if used.size.x <= 0 or used.size.y <= 0:
		return Rect2(Vector2.ZERO, texture.get_size())
	return Rect2(used.position, used.size)


func _draw_trimmed_texture(texture_key: String, destination_rect: Rect2, modulate: Color = Color.WHITE) -> bool:
	var texture := _textures.get(texture_key, null) as Texture2D
	if texture == null:
		return false

	var region := _texture_regions.get(texture_key, Rect2(Vector2.ZERO, texture.get_size())) as Rect2
	if region.size == Vector2.ZERO:
		draw_texture_rect(texture, destination_rect, false, modulate)
	else:
		draw_texture_rect_region(texture, destination_rect, region, modulate)
	return true


func _update_viewport_if_needed() -> void:
	var viewport_rect: Rect2 = get_viewport_rect()
	if viewport_rect.size == Vector2.ZERO or viewport_rect.size == _viewport_size:
		return
	_refresh_viewport(viewport_rect)


func _refresh_viewport(viewport_rect: Rect2) -> void:
	var previous_arena: Rect2 = _arena_rect
	var previous_size: Vector2 = _viewport_size

	_viewport_size = viewport_rect.size
	if _viewport_size == Vector2.ZERO:
		_viewport_size = DEFAULT_CANVAS

	_arena_rect = Rect2(
		Vector2(HUD_PANEL_WIDTH + HUD_PANEL_GAP + 8.0, _viewport_size.y * 0.01),
		Vector2(
			_viewport_size.x - (HUD_PANEL_WIDTH + HUD_PANEL_GAP + 20.0),
			_viewport_size.y * 0.975
		)
	)
	var width_based_size: float = floor((_arena_rect.size.x - (_current_level_columns - 1) * BRICK_COLUMN_GAP) / maxf(1.0, float(_current_level_columns)))
	var height_based_size: float = floor((_viewport_size.y * BRICK_VERTICAL_FRACTION - (_current_level_rows - 1) * BRICK_ROW_GAP) / maxf(1.0, float(_current_level_rows)))
	var brick_edge := clampf(minf(width_based_size, height_based_size), MIN_BRICK_EDGE, MAX_BRICK_EDGE)
	_brick_size = Vector2(brick_edge, brick_edge)
	_base_paddle_size = Vector2(
		clampf(_arena_rect.size.x * 0.115, 160.0, 220.0),
		clampf(_viewport_size.y * 0.028, 20.0, 28.0)
	)
	if previous_size == Vector2.ZERO:
		_paddle_size = _base_paddle_size
		_reset_paddle()
	else:
		var normalized: Vector2 = (_paddle_position - previous_arena.position) / previous_arena.size
		_paddle_position = _arena_rect.position + normalized * _arena_rect.size
		_paddle_position.y = _paddle_rest_y()
		_mouse_x = _paddle_position.x

		for ball in _balls:
			var ball_norm: Vector2 = (ball.position - previous_arena.position) / previous_arena.size
			ball.position = _arena_rect.position + ball_norm * _arena_rect.size
		for powerup in _powerups:
			var power_norm: Vector2 = (powerup.position - previous_arena.position) / previous_arena.size
			powerup.position = _arena_rect.position + power_norm * _arena_rect.size
		for laser in _lasers:
			var laser_norm: Vector2 = (laser.position - previous_arena.position) / previous_arena.size
			laser.position = _arena_rect.position + laser_norm * _arena_rect.size

	_layout_bricks()
	_build_rain_field()


func _build_rain_field() -> void:
	_rain_streaks.clear()
	for _index in range(54):
		_rain_streaks.append({
			"x": randf_range(0.0, _viewport_size.x),
			"y": randf_range(0.0, _viewport_size.y),
			"length": randf_range(36.0, 84.0),
			"speed": randf_range(440.0, 780.0),
			"alpha": randf_range(0.12, 0.32)
		})


func _update_rain(delta: float) -> void:
	for streak in _rain_streaks:
		streak["y"] = float(streak["y"]) + float(streak["speed"]) * delta
		streak["x"] = float(streak["x"]) - delta * 78.0
		if float(streak["y"]) > _viewport_size.y + 100.0:
			streak["y"] = randf_range(-200.0, -20.0)
			streak["x"] = randf_range(0.0, _viewport_size.x + 120.0)


func _draw_rain(offset: Vector2) -> void:
	for streak in _rain_streaks:
		var start := Vector2(float(streak["x"]), float(streak["y"])) + offset * 0.35
		var length := float(streak["length"])
		var end := start + Vector2(-length * 0.22, length)
		draw_line(start, end, Color(1.0, 1.0, 1.0, float(streak["alpha"])), 1.4)


func _draw_fallback_backdrop(offset: Vector2) -> void:
	var alley_top: Rect2 = Rect2(Vector2.ZERO, Vector2(_viewport_size.x, _viewport_size.y * 0.62))
	var floor_rect: Rect2 = Rect2(Vector2(0.0, _viewport_size.y * 0.55), Vector2(_viewport_size.x, _viewport_size.y * 0.45))
	draw_rect(alley_top, Color("121826"), true)
	draw_rect(floor_rect, Color("060a12"), true)

	for strip_index in range(7):
		var x: float = _viewport_size.x * (0.08 + strip_index * 0.13)
		var strip_color: Color = Color("5ce1e6")
		match strip_index % 3:
			1:
				strip_color = Color("f15bb5")
			2:
				strip_color = Color("fee440")
		var building_rect: Rect2 = Rect2(Vector2(x, 42.0), Vector2(_viewport_size.x * 0.08, _viewport_size.y * 0.42))
		draw_rect(_offset_rect(building_rect, offset * 0.1), strip_color.darkened(0.72), true)
		draw_rect(_offset_rect(Rect2(building_rect.position + Vector2(12.0, 48.0), Vector2(building_rect.size.x - 24.0, 28.0)), offset * 0.1), strip_color, true)
		draw_rect(_offset_rect(Rect2(building_rect.position + Vector2(12.0, 92.0), Vector2(building_rect.size.x - 34.0, 22.0)), offset * 0.1), strip_color.lightened(0.18), true)

	for lane_index in range(12):
		var lane_y: float = floor_rect.position.y + lane_index * 28.0
		draw_line(
			Vector2(0.0, lane_y) + offset * 0.2,
			Vector2(_viewport_size.x, lane_y + lane_index * 6.0) + offset * 0.2,
			Color("234e70").lerp(Color("5ce1e6"), 0.24),
			1.0
		)


func _draw_arena_frame(offset: Vector2) -> void:
	var glow_rect: Rect2 = _arena_rect.grow(14.0)
	draw_rect(_offset_rect(glow_rect, offset * 0.45), Color("4cc9f024"), true)
	draw_rect(_offset_rect(_arena_rect, offset * 0.25), Color("f8f9fa10"), true)
	draw_rect(_offset_rect(_arena_rect, offset * 0.25), Color("d9f0ff55"), false, 3.0)
	draw_line(
		Vector2(_arena_rect.position.x, _arena_rect.end.y + 14.0) + offset * 0.1,
		Vector2(_arena_rect.end.x, _arena_rect.end.y + 14.0) + offset * 0.1,
		Color("5ce1e655"),
		2.0
	)


func _draw_bricks(offset: Vector2) -> void:
	for brick in _bricks:
		if not brick.alive:
			continue
		var brick_rect: Rect2 = _offset_rect(brick.rect, offset * 0.25)
		var brick_color: Color = brick.tint.lightened(brick.flash * 0.45)
		var drew_texture := _draw_trimmed_texture(brick.texture_key, brick_rect)
		if not drew_texture:
			var fallback_texture_key := _fallback_brick_texture_key(brick.kind)
			var fallback_modulate := Color.WHITE if brick.kind == "gold" else brick_color
			drew_texture = _draw_trimmed_texture(fallback_texture_key, brick_rect, fallback_modulate)

		if not drew_texture:
			draw_rect(brick_rect, brick_color.darkened(0.22), true)
			draw_rect(brick_rect.grow(-3.0), brick_color, true)
			draw_rect(brick_rect, Color(1.0, 1.0, 1.0, 0.35), false, 2.0)

		if brick.flash > 0.0:
			draw_rect(brick_rect.grow(-2.0), Color(1.0, 1.0, 1.0, 0.08 + brick.flash * 0.16), true)
			draw_rect(brick_rect, Color(1.0, 1.0, 1.0, 0.18 + brick.flash * 0.18), false, 2.0)

		if brick.hp > 1 and not drew_texture:
			for armor_index in range(brick.hp - 1):
				var y := brick_rect.position.y + brick_rect.size.y * (0.38 + armor_index * 0.16)
				draw_line(
					Vector2(brick_rect.position.x + 8.0, y),
					Vector2(brick_rect.end.x - 8.0, y),
					Color("f8f9fa"),
					2.0
				)


func _fallback_brick_texture_key(kind: String) -> String:
	if kind == "steel":
		return "brick_steel"
	if kind == "gold":
		return "brick_gold"
	return "brick_base"


func _draw_paddle(offset: Vector2) -> void:
	var paddle_rect: Rect2 = _offset_rect(_paddle_rect(), offset * 0.35)
	var texture_name: String = "paddle_laser" if _effect_timers["laser"] > 0.0 else "paddle"
	if not _draw_trimmed_texture(texture_name, paddle_rect):
		draw_rect(paddle_rect, Color("111827"), true)
		draw_rect(paddle_rect.grow(-4.0), Color("ffca3a"), true)
		draw_rect(Rect2(paddle_rect.position + Vector2(18.0, 8.0), Vector2(paddle_rect.size.x - 36.0, paddle_rect.size.y - 16.0)), Color("4cc9f0"), true)
		draw_rect(paddle_rect, Color("f8f9fa"), false, 2.0)

	if _effect_timers["laser"] > 0.0:
		draw_circle(_paddle_position + Vector2(-_paddle_size.x * 0.34, -_paddle_size.y * 0.2) + offset * 0.35, 6.0, Color("ff4d6d"))
		draw_circle(_paddle_position + Vector2(_paddle_size.x * 0.34, -_paddle_size.y * 0.2) + offset * 0.35, 6.0, Color("ff4d6d"))


func _draw_balls(offset: Vector2) -> void:
	for ball in _balls:
		for trail_index in range(ball.trail.size()):
			var trail_pos: Vector2 = ball.trail[trail_index] + offset * 0.5
			var alpha: float = float(trail_index + 1) / maxf(1.0, float(ball.trail.size()))
			draw_circle(trail_pos, ball.radius * alpha * 0.52, Color(1.0, 1.0, 1.0, alpha * 0.2))

		var center: Vector2 = ball.position + offset * 0.5
		var size: Vector2 = Vector2(ball.radius * 2.9, ball.radius * 2.9)
		if not _draw_trimmed_texture("ball", Rect2(center - size * 0.5, size)):
			draw_circle(center, ball.radius * 1.1, Color("ffffff"))
			draw_circle(center + Vector2(-ball.radius * 0.32, -ball.radius * 0.32), ball.radius * 0.54, Color("f15bb5"))
			draw_circle(center + Vector2(ball.radius * 0.24, ball.radius * 0.24), ball.radius * 0.42, Color("7bdff2"))


func _draw_lasers(offset: Vector2) -> void:
	for laser in _lasers:
		var start: Vector2 = laser.position + offset * 0.3
		var end: Vector2 = start + Vector2(0.0, -32.0)
		draw_line(start, end, Color("ff4d6d"), 4.0)
		draw_circle(start, 4.0, Color("ffe5ec"))


func _draw_powerups(offset: Vector2) -> void:
	var font := ThemeDB.fallback_font
	var font_size: int = 24

	for powerup in _powerups:
		var rect: Rect2 = Rect2(powerup.position + offset * 0.25 - Vector2(22.0, 14.0), Vector2(44.0, 28.0))
		var tint: Color = POWERUP_COLORS.get(powerup.type, Color.WHITE)
		if not _draw_trimmed_texture("powerup_capsule", rect, tint):
			draw_rect(rect, tint.darkened(0.2), true)
			draw_rect(rect, Color(1.0, 1.0, 1.0, 0.3), false, 2.0)
		if font != null:
			var label: String = POWERUP_LABELS.get(powerup.type, "?")
			draw_string(font, rect.position + Vector2(rect.size.x * 0.5 - 8.0, rect.size.y * 0.68), label, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, Color("08111d"))


func _draw_sparks(offset: Vector2) -> void:
	for spark in _sparks:
		draw_circle(
			spark.position + offset * 0.2,
			spark.radius,
			Color(spark.color.r, spark.color.g, spark.color.b, spark.life)
		)


func _update_sparks(delta: float) -> void:
	if _sparks.is_empty():
		return

	var survivors: Array = []
	for spark in _sparks:
		spark.position += spark.velocity * delta
		spark.velocity *= 0.92
		spark.life -= delta * 1.7
		if spark.life > 0.0:
			survivors.append(spark)
	_sparks = survivors


func _spawn_sparks(at_position: Vector2, tint: Color, count: int) -> void:
	for _index in range(count):
		var spark := SparkState.new()
		spark.position = at_position
		spark.velocity = Vector2.RIGHT.rotated(randf_range(0.0, TAU)) * randf_range(80.0, 240.0)
		spark.color = tint
		spark.radius = randf_range(1.8, 4.4)
		spark.life = randf_range(0.35, 0.65)
		_sparks.append(spark)


func _paddle_rect() -> Rect2:
	return Rect2(_paddle_position - _paddle_size * 0.5, _paddle_size)


func _circle_intersects_rect(center: Vector2, radius: float, rect: Rect2) -> bool:
	var closest := Vector2(
		clampf(center.x, rect.position.x, rect.end.x),
		clampf(center.y, rect.position.y, rect.end.y)
	)
	return center.distance_squared_to(closest) <= radius * radius


func _collision_normal(center: Vector2, rect: Rect2) -> Vector2:
	var closest := Vector2(
		clampf(center.x, rect.position.x, rect.end.x),
		clampf(center.y, rect.position.y, rect.end.y)
	)
	var delta := center - closest
	if delta.length_squared() > 0.001:
		return delta.normalized()

	var distances := {
		Vector2.LEFT: absf(center.x - rect.position.x),
		Vector2.RIGHT: absf(rect.end.x - center.x),
		Vector2.UP: absf(center.y - rect.position.y),
		Vector2.DOWN: absf(rect.end.y - center.y)
	}
	var best_normal := Vector2.UP
	var best_distance := INF
	for normal in distances.keys():
		var distance := float(distances[normal])
		if distance < best_distance:
			best_distance = distance
			best_normal = normal
	return best_normal


func _offset_rect(rect: Rect2, offset: Vector2) -> Rect2:
	return Rect2(rect.position + offset, rect.size)


func _consume_primary_action() -> bool:
	var pressed := _primary_action_pressed
	_primary_action_pressed = false
	return pressed


func _toggle_pause() -> void:
	if _phase in ["splash", "level_intro", "campaign_complete", "game_over"]:
		return
	_paused = not _paused
	_emit_overlay()
