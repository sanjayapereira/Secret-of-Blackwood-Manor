extends Node2D

const MAIN_MENU_SCENE: PackedScene = preload("res://Scenes/UI/MainMenu.tscn")

@onready var replay_button: Button = $EndButtons/ReplayButton
@onready var exit_button: Button = $EndButtons/ExitButton


func _ready() -> void:
	replay_button.pressed.connect(_on_replay_pressed)
	exit_button.pressed.connect(_on_exit_pressed)


func _on_replay_pressed() -> void:
	var session := get_tree().root.get_node_or_null("GameSession")
	if session != null:
		session.call("reset_run")
	get_tree().change_scene_to_packed(MAIN_MENU_SCENE)


func _on_exit_pressed() -> void:
	get_tree().quit()
