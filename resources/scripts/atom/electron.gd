extends Node3D

var is_scaling := false

func scale_effect():
	if is_scaling:
		return 
	is_scaling = true 
	var scale_before = scale
	var target_scale = scale_before * 1.5
	var tween_scaleup = get_tree().create_tween()
	tween_scaleup.tween_property(self, "scale", target_scale, 0.08).set_trans(Tween.TRANS_CUBIC)
	await tween_scaleup.finished 
	var tween_scaledown = get_tree().create_tween()
	tween_scaledown.tween_property(self, "scale", scale_before, 0.08).set_trans(Tween.TRANS_CUBIC)
	await tween_scaledown.finished  
	is_scaling = false

func on_click():
	scale_effect()
