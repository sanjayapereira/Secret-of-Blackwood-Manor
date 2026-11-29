extends Area2D

const DIARY_SCENE: PackedScene = preload("res://Scenes/Tasks/diery.tscn")
const LABEL_FADER = preload("res://Scripts/label_fader.gd")

const BLUR_SHADER_CODE := """
shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform float blur_amount = 3.0;

void fragment() {
	vec2 pixel_step = SCREEN_PIXEL_SIZE * blur_amount;
	vec4 blurred = vec4(0.0);
	for (int x = -2; x <= 2; x++) {
		for (int y = -2; y <= 2; y++) {
			vec2 offset_uv = vec2(float(x), float(y)) * pixel_step;
			blurred += textureLod(screen_texture, SCREEN_UV + offset_uv, 1.5);
		}
	}
	COLOR = blurred / 25.0;
	COLOR.a = 1.0;
}
"""

var detective_nearby := false
var diary_opened := false
var prompt: Label
var game_session: Node


func _ready() -> void:
	prompt = get_node_or_null("Label") as Label
	if prompt == null:
		push_error("Study diary Area2D needs a Label child.")
		return
	prompt.text = "Press E"
	prompt.hide()
	game_session = get_tree().root.get_node_or_null("GameSession")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and not diary_opened and is_instance_valid(prompt):
		detective_nearby = true
		LABEL_FADER.show_now(prompt)


func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D and is_instance_valid(prompt):
		detective_nearby = false
		LABEL_FADER.hide_slowly(prompt)


func _unhandled_input(event: InputEvent) -> void:
	if not detective_nearby or diary_opened or not event.is_action_pressed("interact"):
		return
	get_viewport().set_input_as_handled()
	diary_opened = true
	LABEL_FADER.hide_slowly(prompt)
	if game_session != null:
		game_session.set("gameplay_active", false)

	var overlay := CanvasLayer.new()
	overlay.name = "DiaryOverlay"
	overlay.layer = 20
	get_tree().root.add_child(overlay)

	var blur := ColorRect.new()
	blur.name = "StudyRoomBlur"
	blur.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var material := ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = BLUR_SHADER_CODE
	material.shader = shader
	blur.material = material
	overlay.add_child(blur)
	overlay.add_child(DIARY_SCENE.instantiate())
