extends Area2D

const LABEL_FADER = preload("res://Scripts/label_fader.gd")
const LOCKER_SCENE: PackedScene = preload("res://Scenes/Tasks/locker.tscn")
const BLUR_SHADER_CODE := """
shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
void fragment() {
	COLOR = textureLod(screen_texture, SCREEN_UV, 2.0);
}
"""

@onready var prompt: Label = $Label
@onready var hint_panel: TextureRect = get_node_or_null("../hint") as TextureRect

var detective_nearby := false
var hint_seen := false
var hint_visible := false
var solved := false


func _ready() -> void:
	prompt.text = "Press E to inspect locker"
	prompt.hide()
	if hint_panel != null:
		hint_panel.hide()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and not solved:
		detective_nearby = true
		LABEL_FADER.show_now(prompt)


func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		detective_nearby = false
		if hint_visible:
			_hide_hint()
		LABEL_FADER.hide_slowly(prompt)


func _unhandled_input(event: InputEvent) -> void:
	if not detective_nearby or solved or not (event is InputEventKey):
		return
	if not event.pressed or event.echo:
		return

	if event.physical_keycode == KEY_E and not hint_seen:
		get_viewport().set_input_as_handled()
		_show_hint()
	elif event.physical_keycode == KEY_H and hint_seen:
		get_viewport().set_input_as_handled()
		_solve_locker()


func _show_hint() -> void:
	hint_seen = true
	hint_visible = true
	if hint_panel != null:
		hint_panel.show()
	prompt.text = "Press H to solve"
	LABEL_FADER.show_now(prompt)


func _hide_hint() -> void:
	hint_visible = false
	if hint_panel != null:
		hint_panel.hide()
	if detective_nearby and not solved:
		prompt.text = "Press H to solve"
		LABEL_FADER.show_now(prompt)


func _solve_locker() -> void:
	solved = true
	hint_visible = false
	if hint_panel != null:
		hint_panel.hide()
	LABEL_FADER.hide_slowly(prompt)
	monitoring = false
	monitorable = false
	_open_locker_scene()


func _open_locker_scene() -> void:
	var session := get_tree().root.get_node_or_null("GameSession")
	if session != null:
		session.set("gameplay_active", false)

	var overlay := CanvasLayer.new()
	overlay.name = "AtticLockerOverlay"
	overlay.layer = 10
	get_tree().root.add_child(overlay)
	var blur := ColorRect.new()
	blur.name = "AtticBlur"
	blur.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	blur.mouse_filter = Control.MOUSE_FILTER_STOP
	var material := ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = BLUR_SHADER_CODE
	material.shader = shader
	blur.material = material
	overlay.add_child(blur)

	var locker_scene := LOCKER_SCENE.instantiate()
	locker_scene.name = "LockerPuzzle"
	overlay.add_child(locker_scene)
	var hint_texture := locker_scene.get_node_or_null("hintToSolve") as TextureRect
	if hint_texture != null:
		await get_tree().create_timer(10.0).timeout
		if is_instance_valid(hint_texture):
			hint_texture.hide()
