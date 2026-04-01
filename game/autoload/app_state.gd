extends Node

signal state_changed

var runtime_config: Dictionary = {}
var session: Dictionary = {}
var bridge_status: Dictionary = {
	"available": false,
	"status": "inactive",
	"last_message": ""
}
var websocket_status: String = "idle"
var last_error: String = ""
var logs: Array[String] = []


func _ready() -> void:
	log_message("AppState ready.")


func set_runtime_config(payload: Dictionary) -> void:
	runtime_config = payload.duplicate(true)
	log_message("Runtime config updated.")
	state_changed.emit()


func set_session(payload: Dictionary) -> void:
	session = payload.duplicate(true)
	log_message("Session updated.")
	state_changed.emit()


func set_bridge_status(payload: Dictionary) -> void:
	bridge_status = payload.duplicate(true)
	state_changed.emit()


func set_websocket_status(value: String) -> void:
	websocket_status = value
	state_changed.emit()


func set_last_error(message: String) -> void:
	last_error = message
	if message != "":
		log_message("Error: %s" % message)
	state_changed.emit()


func log_message(message: String) -> void:
	var stamped := "[%s] %s" % [int(Time.get_unix_time_from_system()), message]
	logs.append(stamped)
	if logs.size() > 24:
		logs = logs.slice(logs.size() - 24, logs.size())
	state_changed.emit()


func get_recent_logs(limit: int = 8) -> Array[String]:
	if limit <= 0:
		return []
	if logs.size() <= limit:
		return logs.duplicate()
	return logs.slice(logs.size() - limit, logs.size())
