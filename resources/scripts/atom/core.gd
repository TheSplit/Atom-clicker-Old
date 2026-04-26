@tool
extends Node3D

signal atom_clicked(source, position)
signal spawn_particles(position)

enum sources {
	core,
	electron
}
@export var proton: PackedScene = load("res://resources/scenes/atom/proton.tscn")
@export var neutron: PackedScene = load("res://resources/scenes/atom/neutron.tscn")
@export var audio_player: AudioStreamPlayer 
@export var center: Marker3D
@export var core: Node3D
@export var ring_container: Node3D
@export var proton_amount: int = 2
@export var neutron_amount: int = 2 
@export var rotation_time: float = 0.1
@export var ring: PackedScene
@export var ring_amount: int = 1
@export var scale_step: float = 0.05
var last_ring_scale: Vector3 = Vector3.ONE
@export_range(0,1) var spacing: float = 0.08
@onready var camera = get_tree().get_nodes_in_group("camera")[0]
var is_hovering_core := false
var is_hovering_electron := false
var accumulated_rotation = Vector3.ZERO
var particle_spawn_position: Vector3
var electron_area


func random_position_from_point(point: Vector3, radius: float) -> Vector3:
	var random_direction = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized()
	return point + random_direction * radius

func spawn_in_core(entity: PackedScene, nucleon_positions: Array, radius: float) -> void:
	var valid_position = false
	var random_position
	
	if nucleon_positions.size() == 0:
		var center_position = center.position if center else Vector3.ZERO
		var first_nucleon = entity.instantiate()
		first_nucleon.position = center_position
		core.add_child(first_nucleon)
		nucleon_positions.append(center_position)
		return
	
	while not valid_position:
		var reference_point = nucleon_positions[randi_range(0, nucleon_positions.size() - 1)]  
		random_position = random_position_from_point(reference_point, radius)
		
		valid_position = true  
		for nucleon in nucleon_positions:
			if random_position.distance_to(nucleon) < spacing:  
				valid_position = false
				break

	var nucleon_instance = entity.instantiate()
	nucleon_instance.position = random_position
	core.add_child(nucleon_instance) 
	nucleon_positions.append(nucleon_instance.position)

func update_core(_proton_amount: int, _neutron_amount: int) -> void:
	for child in core.get_children():
		if child.is_in_group("neuclon"):
			child.queue_free() 
	
	var nucleon_positions: Array = []
	var nucleon_radius = 0.3  

	# Add new protons
	for _x in range(_proton_amount):
		spawn_in_core(proton, nucleon_positions, nucleon_radius)
	
	# Add new neutrons
	for _x in range(_neutron_amount):
		spawn_in_core(neutron, nucleon_positions, nucleon_radius)
		
# Click detection
func is_cursor_in_core() -> bool:
	var was_hit := false
	var space_state = get_world_3d().direct_space_state
	var mouse_pos = get_viewport().get_mouse_position()
	var from = camera.project_ray_origin(mouse_pos)
	var to = from + camera.project_ray_normal(mouse_pos) * 1000
	var query = PhysicsRayQueryParameters3D.new()
	query.from = from
	query.to = to
	query.collide_with_areas = true
	query.collide_with_bodies = true
	var exclude_bodies = [] 
	query.exclude = exclude_bodies
	var results = space_state.intersect_ray(query)
	if results:
		var hit_object = results.collider
		particle_spawn_position = results.position
		if hit_object.is_in_group("neuclon_area"):
			was_hit = true
	return was_hit

func is_cursor_in_electron() -> bool:
	var was_hit := false
	var space_state = get_world_3d().direct_space_state
	var mouse_pos = get_viewport().get_mouse_position()
	var from = camera.project_ray_origin(mouse_pos)
	var to = from + camera.project_ray_normal(mouse_pos) * 1000
	var query = PhysicsRayQueryParameters3D.new()
	query.from = from
	query.to = to
	query.collide_with_areas = true
	query.collide_with_bodies = true
	var exclude_bodies = [] 
	query.exclude = exclude_bodies
	var results = space_state.intersect_ray(query)
	if results:
		var hit_object = results.collider
		particle_spawn_position = results.position
		if hit_object.is_in_group("electron"):
			was_hit = true
			electron_area = hit_object
	return was_hit

func handle_click(event):
	if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if is_hovering_core:
			var source = sources.core
			atom_clicked.emit(source, event.position)
		elif is_hovering_electron:
			var source = sources.electron
			atom_clicked.emit(source, event.position)

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		is_hovering_core = is_cursor_in_core()
		is_hovering_electron = is_cursor_in_electron()
	if event is InputEventMouseButton:
		handle_click(event)

func rotate_core(_rotation_time) -> void:
	var tween = get_tree().create_tween()
	accumulated_rotation.y += 360.0
	accumulated_rotation.x += 45.0
	accumulated_rotation.z += 45.0
	tween.tween_property(core, "rotation_degrees", accumulated_rotation, _rotation_time).set_trans(Tween.TRANS_CUBIC)

# Ring handling 
func ring_add(electron_amount):
	var ring_instance = ring.instantiate()  
	ring_instance.change_electron_amount(electron_amount) 
	ring_instance.rotation = Vector3(randf_range(0, 360), randf_range(0, 360), randf_range(0, 360)) 
	ring_instance.scale = last_ring_scale + Vector3.ONE * scale_step  
	last_ring_scale = ring_instance.scale
	ring_container.add_child(ring_instance)
	
func delete_rings():
	for child in ring_container.get_children():
		if child.is_in_group("atom_ring"):
			child.queue_free()
	
# remember to look into the code here if ring bugs occur
func update_rings(amount):
	var current_ring_amount := 0
	for child in ring_container.get_children():
		if child.is_in_group("atom_ring"):
			current_ring_amount += 1
	if amount >= current_ring_amount:
		var difference = amount - current_ring_amount
		for _x in range(difference):
			ring_add(1)
	else:
		var excess_rings = current_ring_amount - amount
		var removed_rings = 0
		for child in ring_container.get_children():
			if child.is_in_group("atom_ring"):
				child.queue_free()
				removed_rings += 1
				if removed_rings >= excess_rings:
					break
		for x in range(amount):
			ring_add(1)

func _on_atom_clicked(source, position) -> void:
	if source == sources.core:
		rotate_core(rotation_time)
	elif source == sources.electron:
		if electron_area:
			electron_area.on_click()
	audio_player.play()
	spawn_particles.emit(particle_spawn_position)
