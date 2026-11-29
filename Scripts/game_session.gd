extends Node

const INTRO_DURATION := 5.0
const ROUND_DURATION_SECONDS := 120.0 # One shared two-minute timer for the whole game.
const TRANSITION_DURATION := 2.0
const LIVING_ROOM_SCENE = preload("res://Rooms/living_room.tscn")

var gameplay_active := false
var has_cassette := false
var _countdown_active := false
var _elapsed_seconds := 0.0
var _run_initialized := false
var _timer_label: Label


func _ready() -> void:
	var hud := CanvasLayer.new()
	hud.name = "CountdownHud"
	hud.layer = 100
	add_child(hud)

	_timer_label = Label.new()
	_timer_label.name = "CountdownLabel"
	_timer_label.anchor_left = 0.5
	_timer_label.anchor_right = 0.5
	_timer_label.offset_left = -90.0
	_timer_label.offset_top = 8.0
	_timer_label.offset_right = 90.0
	_timer_label.offset_bottom = 52.0
	_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_timer_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_timer_label.add_theme_font_size_override("font_size", 30)
	_timer_label.add_theme_color_override("font_color", Color(0.96, 0.87, 0.69))
	_timer_label.add_theme_color_override("font_outline_color", Color(0.13, 0.09, 0.06))
	_timer_label.add_theme_constant_override("outline_size", 5)
	_timer_label.hide()
	hud.add_child(_timer_label)


func start_bedroom_sequence() -> void:
	if _timer_label == null:
		push_error("Countdown HUD was not initialized.")
		return
	if _run_initialized:
		gameplay_active = true
		return

	_run_initialized = true
	gameplay_active = false
	_countdown_active = false
	_elapsed_seconds = 0.0
	_timer_label.hide()
	_set_bedroom_overlay_visible(true)

	await get_tree().create_timer(INTRO_DURATION).timeout
	_set_bedroom_overlay_visible(false)
	gameplay_active = true
	_countdown_active = true
	_update_timer_label()
	_timer_label.show()


func reset_run() -> void:
	_run_initialized = false
	gameplay_active = false
	has_cassette = false
	get_tree().root.set_meta("has_cassette", false)
	_countdown_active = false
	_elapsed_seconds = 0.0
	if _timer_label != null:
		_timer_label.hide()
		_timer_label.modulate = Color.WHITE


func _process(delta: float) -> void:
	if not _countdown_active:
		return

	_elapsed_seconds = minf(ROUND_DURATION_SECONDS, _elapsed_seconds + delta)
	_update_timer_label()
	if _elapsed_seconds >= ROUND_DURATION_SECONDS:
		_countdown_active = false
		_finish_countdown()


func _finish_countdown() -> void:
	gameplay_active = false
	var current_scene := get_tree().current_scene
	if current_scene != null:
		var fade := create_tween()
		fade.set_parallel(true)
		fade.tween_property(current_scene, "modulate", Color(1, 1, 1, 0), TRANSITION_DURATION)
		fade.tween_property(_timer_label, "modulate", Color(1, 1, 1, 0), TRANSITION_DURATION)
		await fade.finished

	_timer_label.hide()
	_timer_label.modulate = Color.WHITE
	var result := get_tree().change_scene_to_packed(LIVING_ROOM_SCENE)
	if result == OK:
		gameplay_active = true
	else:
		push_error("Could not load the living room after the countdown.")


func _set_bedroom_overlay_visible(is_visible: bool) -> void:
	for item in get_tree().get_nodes_in_group("bedroom_intro_overlay"):
		if item is CanvasItem:
			item.visible = is_visible


func _update_timer_label() -> void:
	if _timer_label == null:
		return
	var total_seconds := floori(_elapsed_seconds)
	var minutes := floori(float(total_seconds) / 60.0)
	_timer_label.text = "%02d:%02d" % [minutes, total_seconds % 60]
