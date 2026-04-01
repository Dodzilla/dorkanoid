class_name RealtimeSocket
extends Node

signal connection_state_changed(state: String)
signal json_message_received(payload: Variant)

var _socket := WebSocketPeer.new()
var _state: String = "idle"


func connect_to_endpoint(url: String) -> void:
	close()
	var result := _socket.connect_to_url(url)
	if result != OK:
		_state = "error"
		connection_state_changed.emit(_state)
		return
	_state = "connecting"
	connection_state_changed.emit(_state)
	set_process(true)


func close() -> void:
	if _socket.get_ready_state() != WebSocketPeer.STATE_CLOSED:
		_socket.close()
	_state = "idle"
	connection_state_changed.emit(_state)
	set_process(false)


func send_json(payload: Variant) -> int:
	if _socket.get_ready_state() != WebSocketPeer.STATE_OPEN:
		return ERR_UNCONFIGURED
	return _socket.send_text(JSON.stringify(payload))


func _process(_delta: float) -> void:
	_socket.poll()
	var state := _socket.get_ready_state()
	if state == WebSocketPeer.STATE_OPEN and _state != "open":
		_state = "open"
		connection_state_changed.emit(_state)
	elif state == WebSocketPeer.STATE_CONNECTING and _state != "connecting":
		_state = "connecting"
		connection_state_changed.emit(_state)
	elif state == WebSocketPeer.STATE_CLOSED and _state != "closed":
		_state = "closed"
		connection_state_changed.emit(_state)

	while state == WebSocketPeer.STATE_OPEN and _socket.get_available_packet_count() > 0:
		var message := _socket.get_packet().get_string_from_utf8()
		json_message_received.emit(JSON.parse_string(message))

