extends Node2D

const FIRST_ROOM = preload("res://Rooms/bedroom.tscn")
const DISPLAY_TIME := 10.0
const FADE_TIME := 1.5


func _ready() -> void:
	await get_tree().create_timer(DISPLAY_TIME).timeout
	var fade := create_tween()
	fade.tween_property(self, "modulate", Color(1, 1, 1, 0), FADE_TIME)
	await fade.finished
	get_tree().change_scene_to_packed(FIRST_ROOM)
