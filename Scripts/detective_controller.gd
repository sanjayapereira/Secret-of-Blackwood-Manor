extends CharacterBody2D

@export var move_speed: float = 220.0

@onready var sprite: AnimatedSprite2D = $Sprite2D
@onready var walk_audio: AudioStreamPlayer = $WalkAudio

var facing_animation: StringName = &"default"


func _physics_process(_delta: float) -> void:
	var session := get_tree().root.get_node_or_null("GameSession")
	if session != null and not bool(session.get("gameplay_active")):
		velocity = Vector2.ZERO
		move_and_slide()
		_stop_walk_audio()
		return

	var direction := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
	)
	if direction.length_squared() > 1.0:
		direction = direction.normalized()
	velocity = direction * move_speed
	move_and_slide()
	if direction == Vector2.ZERO:
		_stop_walk_audio()
	elif not walk_audio.playing:
		walk_audio.play()

	if direction == Vector2.ZERO:
		if sprite.animation != &"default" or not sprite.is_playing():
			sprite.flip_h = false
			sprite.play(&"default")
		facing_animation = &"default"
		return

	if absf(direction.x) > absf(direction.y):
		facing_animation = &"right"
		sprite.flip_h = direction.x < 0.0
	else:
		sprite.flip_h = false
		facing_animation = &"down" if direction.y > 0.0 else &"up"

	if sprite.animation != facing_animation or not sprite.is_playing():
		sprite.play(facing_animation)


func _stop_walk_audio() -> void:
	if walk_audio.playing:
		walk_audio.stop()
