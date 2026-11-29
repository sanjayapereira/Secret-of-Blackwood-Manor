extends RefCounted

const TWEEN_META := &"_label_fader_tween"
const BASE_ALPHA_META := &"_label_fader_base_alpha"


static func hide_slowly(label: CanvasItem, duration: float = 2.0) -> void:
	if not is_instance_valid(label):
		return
	_cancel_fade(label)
	if not label.visible:
		return
	if not label.has_meta(BASE_ALPHA_META):
		label.set_meta(BASE_ALPHA_META, label.modulate.a)

	var tween := label.create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	label.set_meta(TWEEN_META, tween)
	tween.tween_property(label, "modulate:a", 0.0, duration)
	tween.tween_callback(func() -> void:
		if not is_instance_valid(label):
			return
		label.hide()
		var tint := label.modulate
		tint.a = float(label.get_meta(BASE_ALPHA_META, 1.0))
		label.modulate = tint
		label.remove_meta(TWEEN_META)
	)


static func show_now(label: CanvasItem) -> void:
	if not is_instance_valid(label):
		return
	_cancel_fade(label)
	if label.has_meta(BASE_ALPHA_META):
		var tint := label.modulate
		tint.a = float(label.get_meta(BASE_ALPHA_META))
		label.modulate = tint
	label.show()


static func _cancel_fade(label: CanvasItem) -> void:
	if not label.has_meta(TWEEN_META):
		return
	var old_tween: Variant = label.get_meta(TWEEN_META)
	if old_tween is Tween and old_tween.is_valid():
		old_tween.kill()
	label.remove_meta(TWEEN_META)
