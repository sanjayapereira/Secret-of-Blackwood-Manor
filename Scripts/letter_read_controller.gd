extends Node2D

const WIN_SCENE: PackedScene = preload("res://Scenes/UI/win.tscn")
const LETTER_DISPLAY_SECONDS := 7.0
const FADE_SECONDS := 2.0


func _ready() -> void:
	await get_tree().create_timer(LETTER_DISPLAY_SECONDS).timeout
	if is_inside_tree():
		await _fade_to_win()


func _fade_to_win() -> void:
	var letter_layer := get_parent() as CanvasLayer
	if letter_layer == null:
		return
	var result := get_tree().change_scene_to_packed(WIN_SCENE)
	if result != OK:
		push_error("Could not open res://Scenes/UI/win.tscn after the letter.")
		return
	await get_tree().process_frame
	var win_scene := get_tree().current_scene as CanvasItem
	if win_scene != null:
		win_scene.modulate.a = 0.0
		var fade_in := win_scene.create_tween()
		fade_in.tween_property(win_scene, "modulate:a", 1.0, FADE_SECONDS)
		fade_in.parallel().tween_property(letter_layer, "modulate:a", 0.0, FADE_SECONDS)
		await fade_in.finished
	letter_layer.queue_free()
