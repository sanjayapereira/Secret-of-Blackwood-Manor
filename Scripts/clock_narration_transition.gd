extends Node2D

const DINING_ROOM = preload("res://Rooms/dining_room.tscn")
const DISPLAY_SECONDS := 10.0
const FADE_SECONDS := 2.0


func _ready() -> void:
	var scene_tree := get_tree()
	await scene_tree.create_timer(DISPLAY_SECONDS).timeout
	var fade_out := create_tween()
	fade_out.tween_property(self, "modulate:a", 0.0, FADE_SECONDS)
	await fade_out.finished

	var result := scene_tree.change_scene_to_packed(DINING_ROOM)
	if result != OK:
		push_error("Could not load the dining room after the clock narration.")
		return

	await scene_tree.process_frame
	var dining_room := scene_tree.current_scene as CanvasItem
	if dining_room != null:
		dining_room.modulate = Color(1, 1, 1, 0)
		var fade_in := dining_room.create_tween()
		fade_in.tween_property(dining_room, "modulate:a", 1.0, FADE_SECONDS)
		await fade_in.finished

	var game_session := scene_tree.root.get_node_or_null("GameSession")
	if game_session != null:
		game_session.set("gameplay_active", true)
