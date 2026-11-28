extends CanvasLayer

signal closed

const CLOCK_SCENE = preload("res://Scenes/Tasks/clock.tscn")
const CLOCK_NARRATION_SCENE = preload("res://Scripts/UI/clock_naration.tscn")
const ROOM_BLUR_SHADER = preload("res://Shaders/room_blur.gdshader")

var _clock: Node


func _ready() -> void:
	layer = 20

	var back_buffer := BackBufferCopy.new()
	back_buffer.name = "RoomBackBuffer"
	back_buffer.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	add_child(back_buffer)

	var blur := ColorRect.new()
	blur.name = "BlurredRoom"
	blur.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	blur.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var blur_material := ShaderMaterial.new()
	blur_material.shader = ROOM_BLUR_SHADER
	blur.material = blur_material
	add_child(blur)

	_clock = CLOCK_SCENE.instantiate()
	_clock.name = "InteractiveClock"
	_clock.connect("three_plays_finished", _on_clock_three_plays_finished)
	add_child(_clock)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		closed.emit()
		queue_free()


func _on_clock_three_plays_finished() -> void:
	get_tree().change_scene_to_packed(CLOCK_NARRATION_SCENE)
