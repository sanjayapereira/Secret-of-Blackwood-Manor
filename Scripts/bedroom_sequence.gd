extends Node2D

const GAME_SESSION_SCRIPT = preload("res://Scripts/game_session.gd")


func _ready() -> void:
	# Keep the shared session available without starting the old automatic intro.
	var session := get_tree().root.get_node_or_null("GameSession")
	if session == null:
		session = GAME_SESSION_SCRIPT.new()
		session.name = "GameSession"
		get_tree().root.add_child(session)
	session.call("start_bedroom_sequence")
