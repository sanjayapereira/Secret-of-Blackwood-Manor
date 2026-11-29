extends Node

const INTRO_DURATION := 7.0
const TRANSITION_DURATION := 2.0
const ANDREW_DEAD_SCENE: PackedScene = preload("res://Scenes/UI/andrew_dead.tscn")
const BACKGROUND_MUSIC: AudioStream = preload("res://assests/background.wav")
@export_range(1.0, 3600.0, 1.0) var game_time_limit_seconds := 240.0

var gameplay_active := true
var has_cassette := false
var _run_initialized := false
var _timer_running := false
var _time_remaining := 0.0
var _timer_label: Label
var _timeout_transition_started := false
var _background_music: AudioStreamPlayer


func _ready() -> void:
	# GameSession is kept under the scene tree root, so this music continues
	# through every scene change, including the main menu and ending screens.
	_background_music = AudioStreamPlayer.new()
	_background_music.name = "BackgroundMusic"
	_background_music.stream = BACKGROUND_MUSIC
	_background_music.volume_db = -3.0
	_background_music.bus = "Master"
	get_tree().root.add_child(_background_music)
	_background_music.play()

	var hud := CanvasLayer.new()
	hud.name = "GameTimerHud"
	hud.layer = 100
	add_child(hud)
	_timer_label = Label.new()
	_timer_label.name = "GameTimerLabel"
	_timer_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_timer_label.anchor_left = 0.5
	_timer_label.anchor_right = 0.5
	_timer_label.offset_left = -100.0
	_timer_label.offset_top = 12.0
	_timer_label.offset_right = 100.0
	_timer_label.offset_bottom = 58.0
	_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_timer_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_timer_label.add_theme_font_size_override("font_size", 32)
	_timer_label.add_theme_color_override("font_color", Color(0.96, 0.87, 0.69))
	_timer_label.add_theme_color_override("font_outline_color", Color(0.13, 0.09, 0.06))
	_timer_label.add_theme_constant_override("outline_size", 5)
	_timer_label.hide()
	hud.add_child(_timer_label)


func ensure_background_music_playing() -> void:
	if _background_music == null or not is_instance_valid(_background_music):
		_background_music = get_tree().root.get_node_or_null("BackgroundMusic") as AudioStreamPlayer
	if _background_music == null:
		_background_music = AudioStreamPlayer.new()
		_background_music.name = "BackgroundMusic"
		_background_music.stream = BACKGROUND_MUSIC
		_background_music.volume_db = -3.0
		_background_music.bus = "Master"
		get_tree().root.add_child(_background_music)
	if not _background_music.playing:
		_background_music.play()


func start_bedroom_sequence() -> void:
	if _run_initialized:
		gameplay_active = true
		return

	_run_initialized = true
	# Allow the player to move as soon as the bedroom scene appears.
	gameplay_active = true
	_start_game_timer()
	_set_bedroom_overlay_visible(true)

	await get_tree().create_timer(INTRO_DURATION).timeout
	await _fade_bedroom_overlay_out()


func reset_run() -> void:
	_run_initialized = false
	gameplay_active = false
	has_cassette = false
	_timer_running = false
	_timeout_transition_started = false
	_time_remaining = game_time_limit_seconds
	_update_timer_label()
	if _timer_label != null:
		_timer_label.hide()
	get_tree().root.set_meta("has_cassette", false)


func stop_game_timer() -> void:
	_timer_running = false
	if _timer_label != null:
		_timer_label.hide()


func _process(delta: float) -> void:
	if not _timer_running:
		return
	_time_remaining = maxf(0.0, _time_remaining - delta)
	_update_timer_label()
	if _time_remaining <= 0.0:
		_timer_running = false
		gameplay_active = false
		_timer_label.hide()
		if not _timeout_transition_started:
			_timeout_transition_started = true
			_show_andrew_dead_scene()


func _start_game_timer() -> void:
	_time_remaining = game_time_limit_seconds
	_timer_running = true
	if _timer_label != null:
		_timer_label.show()
	_update_timer_label()


func _update_timer_label() -> void:
	if _timer_label == null:
		return
	var total_seconds := ceili(_time_remaining)
	var minutes := floori(float(total_seconds) / 60.0)
	var seconds := total_seconds % 60
	_timer_label.text = "%02d:%02d" % [minutes, seconds]


func _show_andrew_dead_scene() -> void:
	var scene_tree := get_tree()
	var transition_layer := CanvasLayer.new()
	transition_layer.name = "TimeoutTransition"
	transition_layer.layer = 200
	var cover := ColorRect.new()
	cover.name = "TimeoutFade"
	cover.color = Color.BLACK
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	transition_layer.add_child(cover)
	scene_tree.root.add_child(transition_layer)
	# Timeout overrides every active room and any root-level UI overlays.
	for child in scene_tree.root.get_children():
		if child is CanvasLayer and child != transition_layer and child.name != "GameTimerHud":
			child.queue_free()
	await scene_tree.process_frame
	var result := scene_tree.change_scene_to_packed(ANDREW_DEAD_SCENE)
	if result != OK:
		transition_layer.queue_free()
		push_error("Could not load res://Scenes/UI/andrew_dead.tscn when time expired.")
		return
	await scene_tree.process_frame
	var dead_scene := scene_tree.current_scene as CanvasItem
	if dead_scene != null:
		dead_scene.modulate.a = 0.0
		var fade_in := cover.create_tween()
		fade_in.tween_property(dead_scene, "modulate:a", 1.0, TRANSITION_DURATION)
		fade_in.parallel().tween_property(cover, "color:a", 0.0, TRANSITION_DURATION)
		await fade_in.finished
	transition_layer.queue_free()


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
