extends CharacterBody2D

@export var move_speed: float = 220.0

@onready var sprite: AnimatedSprite2D = $Sprite2D

var facing_animation: StringName = &"default"


func _physics_process(_delta: float) -> void:
	var session := get_tree().root.get_node_or_null("GameSession")
	if session != null and not bool(session.get("gameplay_active")):
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var direction := Vector2(
		float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT))
			- float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)),
		float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN))
			- float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP))
	)
	if direction.length_squared() > 1.0:
		direction = direction.normalized()
	velocity = direction * move_speed
	move_and_slide()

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
