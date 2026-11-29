
extends AnimatedSprite2D

@onready var audio = $AudioStreamPlayer2D

func play_diary():
	play("open")
	audio.play()
