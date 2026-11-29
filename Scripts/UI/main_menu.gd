extends Control

const INTRO_SCENE = preload("res://Scenes/UI/Intro.tscn")
const SETTINGS_MENU = "res://Scenes/UI/SettingsMenu.tscn"


func _ready() -> void:
	var session := get_tree().root.get_node_or_null("GameSession")
	if session.has_method("ensure_background_music_playing"):
		session.call("ensure_background_music_playing")

func _on_new_game_pressed() -> void:
	var session := get_tree().root.get_node_or_null("GameSession")
	if session != null:
		session.call("reset_run")
	get_tree().change_scene_to_packed(INTRO_SCENE)

func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file(SETTINGS_MENU)

func _on_exit_game_pressed() -> void:
	get_tree().quit()
