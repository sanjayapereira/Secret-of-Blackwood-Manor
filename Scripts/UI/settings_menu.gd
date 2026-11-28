extends Control

@onready var mute_button: TextureButton = $SettingsContent/MuteButton

func _ready() -> void:
	mute_button.set_pressed_no_signal(AudioServer.is_bus_mute(0))

func _on_mute_toggled(muted: bool) -> void:
	AudioServer.set_bus_mute(0, muted)

func _on_back_to_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/UI/MainMenu.tscn")
