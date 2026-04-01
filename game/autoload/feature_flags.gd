extends Node

const DEFAULT_ENVIRONMENT := "local"
const DEFAULT_WEBSOCKET_URL := ""

var _environment: String = DEFAULT_ENVIRONMENT
var _websocket_url: String = DEFAULT_WEBSOCKET_URL
var _player_name: String = "Template Pilot"


func _ready() -> void:
	reload_from_environment()


func reload_from_environment() -> void:
	_environment = _read_env("TAMATA_ENVIRONMENT", DEFAULT_ENVIRONMENT)
	_websocket_url = _read_env("KILLATAMATA_WEBSOCKET_URL", DEFAULT_WEBSOCKET_URL)
	_player_name = _read_env("TAMATA_PLAYER_NAME", "Template Pilot")


func apply_host_config(payload: Dictionary) -> void:
	if payload.has("environment"):
		_environment = String(payload.get("environment"))
	if payload.has("environmentName"):
		_environment = String(payload.get("environmentName"))
	if payload.has("environment_name"):
		_environment = String(payload.get("environment_name"))
	if payload.has("websocketUrl"):
		_websocket_url = String(payload.get("websocketUrl"))
	if payload.has("websocket_url"):
		_websocket_url = String(payload.get("websocket_url"))


func get_environment() -> String:
	return _environment


func get_websocket_url() -> String:
	return _websocket_url


func get_player_name() -> String:
	return _player_name


func describe() -> Dictionary:
	return {
		"environment": _environment,
		"websocket_url": _websocket_url,
		"player_name": _player_name
	}


func _read_env(key: String, fallback: String) -> String:
	var value := OS.get_environment(key)
	return fallback if value == "" else value


