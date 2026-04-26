extends Node2D

@export var emitter: CPUParticles2D
@export var crit_label: Label
@export var stat_label: Label

func emit_particles(add, multiply):
	emitter.emitting = true
	stat_label.text = "+" + str(add) + ", " + "x" + str(multiply)

func on_finished():
	queue_free()
