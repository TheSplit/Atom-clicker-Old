extends Node2D

@export var emitter: CPUParticles2D
@export var label: Label

func change_text(text):
	label.text = str(text)
	
func emit_particles():
	emitter.emitting = true

func on_finished():
	queue_free()
