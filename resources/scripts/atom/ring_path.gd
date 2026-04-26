@tool
extends Path3D

@export var radius: float = 2.0:
	set(value):
		value = maxf(0, value)
		if radius == value:
			return
		radius = value
		recalculate_path()

@export var point_count: int = 4:
	set(value):
		value = maxi(3, value)
		if point_count == value:
			return
		point_count = value
		recalculate_path()

func recalculate_path() -> void:
	curve.point_count = point_count
	curve.closed = true
	
	var control_point_distance := (4.0 / 3.0) * tan(PI / (2 * point_count))
	for i: int in point_count:
		var angle: float = i * TAU / point_count
		var v := Vector3.RIGHT.rotated(Vector3.UP, angle)
		curve.set_point_position(i, radius * v)
		curve.set_point_in(i, radius * control_point_distance * v.rotated(Vector3.UP, -TAU / 4))
		curve.set_point_out(i, radius * control_point_distance * v.rotated(Vector3.UP, TAU / 4))
