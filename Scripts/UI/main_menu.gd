extends Control

const FIRST_ROOM = preload("res://Rooms/bedroom.tscn")
const SETTINGS_MENU = "res://Scenes/UI/SettingsMenu.tscn"

func _on_new_game_pressed() -> void:
	get_tree().change_scene_to_packed(FIRST_ROOM)

func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file(SETTINGS_MENU)

func _on_exit_game_pressed() -> void:
	get_tree().quit()
