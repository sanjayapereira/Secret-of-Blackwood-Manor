extends Node

var music_player: AudioStreamPlayer


func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.name = "BackgroundMusic"
	music_player.stream = load("res://assests/audio/background_music.wav")
	music_player.volume_db = -15.0
	music_player.finished.connect(_on_music_finished)
	add_child(music_player)
	music_player.play()


func _on_music_finished() -> void:
	if music_player.stream != null:
		music_player.play()


func set_music_volume(value: float) -> void:
	music_player.volume_db = linear_to_db(clampf(value, 0.0, 1.0))
