class_name BrowserBridge
extends Node

signal bridge_state_changed(status: Dictionary)
signal host_message_received(message: Dictionary)

@export var poll_interval: float = 0.2

var _bridge_available := false
var _poll_accumulator := 0.0


func _ready() -> void:
	_bridge_available = OS.has_feature("web")
	set_process(_bridge_available)
	_emit_status("ready" if _bridge_available else "inactive")


func _process(delta: float) -> void:
	if not _bridge_available:
		return
	_poll_accumulator += delta
	if _poll_accumulator < poll_interval:
		return
	_poll_accumulator = 0.0
	_consume_host_queue()


func send_to_host(message_type: String, payload: Dictionary = {}) -> bool:
	if not _bridge_available:
		return false
	var message := {
		"type": message_type,
		"payload": payload,
		"sentAt": int(Time.get_unix_time_from_system())
	}
	var script := "window.KillatamataArcade && window.KillatamataArcade.__emitFromGame(%s);" % JSON.stringify(message)
	JavaScriptBridge.eval(script, true)
	return true


func emit_analytics(event_name: String, payload: Dictionary = {}) -> bool:
	if not _bridge_available:
		return false
	var script := "window.KillatamataArcade && window.KillatamataArcade.emitAnalytics(%s, %s);" % [
		JSON.stringify(event_name),
		JSON.stringify(payload)
	]
	JavaScriptBridge.eval(script, true)
	return true


func request_fullscreen() -> bool:
	if not _bridge_available:
		return false
	JavaScriptBridge.eval("window.KillatamataArcade && window.KillatamataArcade.requestFullscreen();", true)
	return true


func _consume_host_queue() -> void:
	var raw: String = String(JavaScriptBridge.eval("window.KillatamataArcade ? window.KillatamataArcade.__consumeHostQueue() : '[]';", true))
	var parsed: Variant = JSON.parse_string(raw)
	if parsed is not Array:
		return
	for item in parsed:
		if item is Dictionary:
			host_message_received.emit(item)
			_emit_status("connected", String(item.get("type", "message")))


func _emit_status(status: String, last_message: String = "") -> void:
	bridge_state_changed.emit({
		"available": _bridge_available,
		"status": status,
		"last_message": last_message
	})
