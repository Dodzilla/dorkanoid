extends Node

const DEFAULT_ENVIRONMENT := "local"

var _environment: String = DEFAULT_ENVIRONMENT
var _player_name: String = "Template Pilot"


func _ready() -> void:
	reload_from_environment()


func reload_from_environment() -> void:
	_environment = _read_env("TAMATA_ENVIRONMENT", DEFAULT_ENVIRONMENT)
	_player_name = _read_env("TAMATA_PLAYER_NAME", "Template Pilot")


func apply_host_config(payload: Dictionary) -> void:
	if payload.has("environment"):
		_environment = String(payload.get("environment"))
	if payload.has("environmentName"):
		_environment = String(payload.get("environmentName"))
	if payload.has("environment_name"):
		_environment = String(payload.get("environment_name"))


func get_environment() -> String:
	return _environment


func get_player_name() -> String:
	return _player_name


func describe() -> Dictionary:
	return {
		"environment": _environment,
		"player_name": _player_name
	}


func _read_env(key: String, fallback: String) -> String:
	var value := OS.get_environment(key)
	return fallback if value == "" else value

