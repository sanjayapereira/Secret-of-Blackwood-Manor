extends Node

const INTRO_DURATION := 5.0
const ROUND_DURATION := 30.0
const TRANSITION_DURATION := 2.0
const LIVING_ROOM_SCENE = preload("res://Rooms/living_room.tscn")

var gameplay_active := false
var _countdown_active := false
var _time_left := ROUND_DURATION
var _timer_label: Label


func _ready() -> void:
	var hud := CanvasLayer.new()
	hud.name = "CountdownHud"
	hud.layer = 100
	add_child(hud)

	_timer_label = Label.new()
	_timer_label.name = "CountdownLabel"
	_timer_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_timer_label.offset_left = -220.0
	_timer_label.offset_top = 24.0
	_timer_label.offset_right = -32.0
	_timer_label.offset_bottom = 78.0
	_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_timer_label.add_theme_font_size_override("font_size", 36)
	_timer_label.add_theme_color_override("font_color", Color.WHITE)
	_timer_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_timer_label.add_theme_constant_override("outline_size", 5)
	_timer_label.hide()
	hud.add_child(_timer_label)


func start_bedroom_sequence() -> void:
	if _timer_label == null:
		push_error("Countdown HUD was not initialized.")
		return

	gameplay_active = false
	_countdown_active = false
	_time_left = ROUND_DURATION
	_timer_label.hide()
	_set_bedroom_overlay_visible(true)

	await get_tree().create_timer(INTRO_DURATION).timeout
	_set_bedroom_overlay_visible(false)
	gameplay_active = true
	_countdown_active = true
	_update_timer_label()
	_timer_label.show()


func _process(delta: float) -> void:
	if not _countdown_active:
		return

	_time_left = maxf(0.0, _time_left - delta)
	_update_timer_label()
	if _time_left <= 0.0:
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
	var total_seconds := ceili(_time_left)
	var minutes := floori(float(total_seconds) / 60.0)
	_timer_label.text = "%02d:%02d" % [minutes, total_seconds % 60]
