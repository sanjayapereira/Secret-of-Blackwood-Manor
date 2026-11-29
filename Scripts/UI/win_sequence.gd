extends Node2D

const MAIN_MENU_SCENE: PackedScene = preload("res://Scenes/UI/MainMenu.tscn")
const HOLD_SECONDS := 7.0
const FADE_SECONDS := 2.0

@onready var image_01: TextureRect = $scene_o1
@onready var image_02: TextureRect = $Scene_02


func _ready() -> void:
	image_02.show()
	image_02.modulate.a = 0.0
	await get_tree().create_timer(HOLD_SECONDS).timeout
	if not is_inside_tree():
		return
	var image_fade := create_tween()
	image_fade.tween_property(image_01, "modulate:a", 0.0, FADE_SECONDS)
	image_fade.parallel().tween_property(image_02, "modulate:a", 1.0, FADE_SECONDS)
	await image_fade.finished
	if is_inside_tree():
		_add_end_buttons()


func _add_end_buttons() -> void:
	var button_layer := CanvasLayer.new()
	button_layer.name = "WinEndButtons"
	button_layer.layer = 128
	add_child(button_layer)
	var replay := Button.new()
	replay.name = "ReplayButton"
	replay.text = "REPLAY"
	replay.mouse_filter = Control.MOUSE_FILTER_STOP
	replay.focus_mode = Control.FOCUS_ALL
	replay.z_index = 100
	replay.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	replay.offset_left = -180.0
	replay.offset_top = -110.0
	replay.offset_right = -20.0
	replay.offset_bottom = -40.0
	replay.add_theme_font_size_override("font_size", 28)
	button_layer.add_child(replay)
	var exit := Button.new()
	exit.name = "ExitButton"
	exit.text = "EXIT"
	exit.mouse_filter = Control.MOUSE_FILTER_STOP
	exit.focus_mode = Control.FOCUS_ALL
	exit.z_index = 100
	exit.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	exit.offset_left = 20.0
	exit.offset_top = -110.0
	exit.offset_right = 180.0
	exit.offset_bottom = -40.0
	exit.add_theme_font_size_override("font_size", 28)
	button_layer.add_child(exit)
	replay.pressed.connect(_on_replay_pressed)
	exit.pressed.connect(_on_exit_pressed)


func _on_replay_pressed() -> void:
	var session := get_tree().root.get_node_or_null("GameSession")
	if session != null:
		session.call("reset_run")
	get_tree().change_scene_to_packed(MAIN_MENU_SCENE)


func _on_exit_pressed() -> void:
	get_tree().quit()
