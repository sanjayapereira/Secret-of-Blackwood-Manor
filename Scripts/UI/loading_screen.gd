extends Control

const MAIN_MENU_PATH := "res://Scenes/UI/MainMenu.tscn"


func _ready() -> void:
	await get_tree().create_timer(3.0).timeout
	if is_inside_tree():
		get_tree().change_scene_to_file(MAIN_MENU_PATH)
