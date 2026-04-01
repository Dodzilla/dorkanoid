class_name SessionContext
extends RefCounted


static func normalize_session(payload: Dictionary) -> Dictionary:
	return {
		"session_id": String(payload.get("sessionId", payload.get("session_id", ""))),
		"player_display_name": String(payload.get("playerDisplayName", payload.get("player_display_name", FeatureFlags.get_player_name()))),
		"auth_token": String(payload.get("authToken", payload.get("auth_token", ""))),
		"roles": payload.get("roles", []),
		"received_at": int(Time.get_unix_time_from_system())
	}
