extends Node

const INTRO_DURATION := 7.0
const TRANSITION_DURATION := 2.0
const LIVING_ROOM_SCENE = preload("res://Rooms/living_room.tscn")

var gameplay_active := true
var has_cassette := false
var _run_initialized := false


func start_bedroom_sequence() -> void:
	if _run_initialized:
		gameplay_active = true
		return

	_run_initialized = true
	# Allow the player to move as soon as the bedroom scene appears.
	gameplay_active = true
	_set_bedroom_overlay_visible(true)

	await get_tree().create_timer(INTRO_DURATION).timeout
	await _fade_bedroom_overlay_out()


func reset_run() -> void:
	_run_initialized = false
	gameplay_active = false
	has_cassette = false
	get_tree().root.set_meta("has_cassette", false)


func _set_bedroom_overlay_visible(is_visible: bool) -> void:
	for item in get_tree().get_nodes_in_group("bedroom_intro_overlay"):
		if item is CanvasItem:
			item.visible = is_visible


func _fade_bedroom_overlay_out() -> void:
	var fade := create_tween()
	var found_overlay := false
	for item in get_tree().get_nodes_in_group("bedroom_intro_overlay"):
		if item is CanvasItem:
			found_overlay = true
			fade.parallel().tween_property(item, "modulate:a", 0.0, TRANSITION_DURATION)
	if found_overlay:
		await fade.finished
	_set_bedroom_overlay_visible(false)
	for item in get_tree().get_nodes_in_group("bedroom_intro_overlay"):
		if item is CanvasItem:
			var tint: Color = item.modulate
			tint.a = 1.0
			item.modulate = tint
