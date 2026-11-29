extends Area2D

const LABEL_FADER = preload("res://Scripts/label_fader.gd")
const PUZZLE_SCENE: PackedScene = preload("res://Scenes/Tasks/PhotoPuzzle/PhotoPuzzle.tscn")
const GAME_SESSION_SCRIPT = preload("res://Scripts/game_session.gd")

var prompt: Label
var detective_nearby := false
var puzzle_opened := false


func _ready() -> void:
	var session := get_tree().root.get_node_or_null("GameSession")
	if session == null:
		session = GAME_SESSION_SCRIPT.new()
		session.name = "GameSession"
		get_tree().root.add_child(session)
	prompt = get_node_or_null("Label") as Label
	if prompt == null:
		prompt = find_child("Label", true, false) as Label
	if prompt == null:
		push_error("Bedroom Area2D needs a Label child for its Press E prompt.")
		return

	prompt.hide()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and is_instance_valid(prompt):
		detective_nearby = true
		LABEL_FADER.show_now(prompt)


func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D and is_instance_valid(prompt):
		detective_nearby = false
		LABEL_FADER.hide_slowly(prompt)


func _unhandled_input(event: InputEvent) -> void:
	if not detective_nearby or puzzle_opened or not event.is_action_pressed("interact"):
		return
	get_viewport().set_input_as_handled()
	puzzle_opened = true
	LABEL_FADER.hide_slowly(prompt)
	var session := get_tree().root.get_node_or_null("GameSession")
	if session != null:
		session.set("gameplay_active", false)

	var overlay := CanvasLayer.new()
	overlay.name = "PhotoPuzzleOverlay"
	overlay.layer = 10
	get_tree().root.add_child(overlay)
	var blur := ColorRect.new()
	blur.name = "BedroomBlur"
	blur.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	blur.mouse_filter = Control.MOUSE_FILTER_STOP
	var shader := Shader.new()
	shader.code = """
	shader_type canvas_item;
	uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
	void fragment() {
		vec4 color = textureLod(screen_texture, SCREEN_UV, 2.0);
		COLOR = vec4(color.rgb, 0.88);
	}
	"""
	var material := ShaderMaterial.new()
	material.shader = shader
	blur.material = material
	overlay.add_child(blur)
	var puzzle := PUZZLE_SCENE.instantiate()
	puzzle.name = "PhotoPuzzle"
	puzzle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	puzzle.set_meta("transition_overlay", overlay)
	overlay.add_child(puzzle)
