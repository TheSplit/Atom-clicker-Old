extends Node3D

var speed := 0.001
var direction := Vector3(1,1,1)

func _physics_process(_delta: float) -> void:
	rotation += Vector3(direction * speed)

func _ready() -> void:
	speed = randf_range(0.001,0.01)
	direction = Vector3(
		[1, -1].pick_random(),[1, -1].pick_random(),[1, -1].pick_random()
	)
