@tool
extends Node3D

@export var path: Path3D
@export var electron: PackedScene
@export var path_follow: PackedScene
@export var electron_amount := 2
@export var marker: Marker3D

func spawn_electrons():
	var spacing: float = 1 / float(electron_amount)
	var last_progress_ratio = 0
	for i in range(electron_amount):
		var electron_instance = electron.instantiate()
		var path_follow_instance = path_follow.instantiate()
		path.add_child(path_follow_instance)
		path_follow_instance.add_child(electron_instance)
		last_progress_ratio = last_progress_ratio + spacing
		path_follow_instance.progress_ratio = last_progress_ratio

func respawn_electrons():
	for child in get_children():
		if child is PathFollow3D:
			child.queue_free()
	spawn_electrons()

func change_electron_amount(value):
	electron_amount = value
	respawn_electrons()

func _ready() -> void:
	spawn_electrons()
