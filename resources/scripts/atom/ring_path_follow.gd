extends PathFollow3D

var speed := 0.002

func _physics_process(_delta: float) -> void:
	progress_ratio += speed
