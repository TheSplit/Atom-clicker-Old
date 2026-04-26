extends Node3D

@export var particle_scene: PackedScene

func spawn_particles(pos: Vector3) -> void:
	var particles = particle_scene.instantiate()
	particles.position = pos
	particles.emitting = true
	add_child(particles)
