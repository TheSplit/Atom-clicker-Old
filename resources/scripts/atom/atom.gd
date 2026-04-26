class_name Atom
extends Node3D

signal add_score(amount)
signal add_exp(amount)
signal change_score(amount)

@export var core: Node
@export var passive_generator_container: Control
@export var semi_generator_container: Node2D
@export var energy_amount_particle: PackedScene = load("res://resources/scenes/particles/energy_amount_particle.tscn")
@export var random_crit_particle: PackedScene = load("res://resources/scenes/particles/critical_hit_particle.tscn")
@export var energy_sources: Node3D
@export var crit_player: AudioStreamPlayer
@export var elements: Array[ElementData]

@onready var UI = get_tree().get_nodes_in_group("UI")[0]
var score := 0
var experience := 0
var energy_per_click := 1
var active_generators: Array[ActiveUpgradePoint]
var passive_generators: Array[PassiveUpgradePoint] 
var semi_generators: Array[SemiUpgradePoint]
var random_generators: Array[RandomUpgradePoint]
var current_element_index: int = 0
var is_scaling := false

func add_passive_generator(generator: PassiveUpgradePoint):
	var generator_scene_instance = generator.scene.instantiate()
	generator_scene_instance.data = generator
	generator_scene_instance.sprite_frames = generator.sprite_frames
	passive_generator_container.add_child(generator_scene_instance)
	
func add_active_generator(generator: ActiveUpgradePoint):
	active_generators.append(generator)
	
func add_semi_generator(generator: SemiUpgradePoint):
	var generator_scene_instance = generator.scene.instantiate()
	generator_scene_instance.data = generator
	semi_generator_container.add_child(generator_scene_instance)

func add_random_generator(generator: RandomUpgradePoint):
	random_generators.append(generator)
	
func get_sum_from_active_generators() -> int:
	var sum: int = 0
	for generator in active_generators:
		sum += generator.add_amount 
	return sum
	
func get_random_multipliers():
	var multiplier_sum = 1
	for generator in random_generators:
		var chance = generator.chance 
		var multiplier = generator.multiply_amount - 1
		var random = randf_range(0,100)
		if random < chance:
			multiplier_sum += multiplier
	return multiplier_sum

func get_random_adds():
	var sum_sum = 0
	for generator in random_generators:
		var chance = generator.chance 
		var add = generator.add_amount
		var random = randf_range(0,100)
		if random < chance:
			sum_sum += add
	return sum_sum

func get_multiplier_from_active_generators():
	var multiplier: float = 1
	for generator in active_generators:
		multiplier += generator.multiply_amount 
	return multiplier
	
func do_random_crit_effect(position, add, multiply):
		spawn_random_crit_particle(position - Vector2(50,50), add, multiply)
		crit_player.play()
	
func _on_atom_clicked(source, position) -> void:
	var random_multipliers = get_random_multipliers()
	var random_adds = get_random_adds()
	if random_adds > 0 or random_multipliers > 1:
		do_random_crit_effect(position, random_adds, random_multipliers)
	var energy_sum = (energy_per_click + get_sum_from_active_generators() + random_adds) * get_multiplier_from_active_generators() * (source + 1) * random_multipliers
	add_to_score(energy_sum)
	spawn_energy_amount_particles(energy_sum, position)

func add_to_score(amount):
	add_to_exp(amount)
	score += amount
	add_score.emit(amount)
	
func add_to_exp(amount):
	experience += amount
	add_exp.emit(amount)
	for i in range(elements.size() - 1, -1, -1): # Iterating this in reverse lol
		var element = elements[i]
		if element == elements[current_element_index]:
			break
		if element.exp_threshold <= experience:
			change_element(elements.find(element))
			break

func load_elements(path: String) -> void:
	var file = FileAccess.open(path, FileAccess.READ)
	if not file:
		push_error("Failed to load elements file")
		return
	
	var json = JSON.new()
	var error = json.parse(file.get_as_text())
	if error != OK:
		push_error("JSON parse error: ", json.get_error_message())
		return
	
	var data = json.get_data()
	for element_data in data["elements"]:
		var element = ElementData.new()
		element.symbol = element_data["symbol"]
		element.element_name = element_data["element_name"]
		element.color = Color(
			element_data["color"][0],
			element_data["color"][1],
			element_data["color"][2],
			element_data["color"][3]
		)
		element.proton_amount = element_data["proton_amount"]
		element.neutron_amount = element_data["neutron_amount"]
		element.electron_amount = element_data["electron_amount"]
		element.exp_threshold = element_data["exp_threshold"]
		elements.append(element)

func _ready() -> void:
	load_elements("res://element_data/elements.json")
	add_to_exp(0)
	add_to_score(0)

# Unused:
func change_to_score(amount):
	score = amount
	change_score.emit(amount)

func spawn_energy_amount_particles(amount: int, pos: Vector2):
	var instance = energy_amount_particle.instantiate()
	instance.change_text(amount)
	instance.position = pos
	add_child(instance)
	instance.emit_particles()

func spawn_random_crit_particle(pos: Vector2, add, multiply):
	var instance = random_crit_particle.instantiate()
	instance.position = pos
	add_child(instance)
	instance.emit_particles(add, multiply)

func scale_effect():
	if experience > 0:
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
	
func change_element(index):
	if index != 0:
		scale_effect()
	current_element_index = index
	var current_element = elements[current_element_index]
	UI.change_element(current_element)
	energy_sources.update_core(current_element.proton_amount, current_element.neutron_amount)
	energy_sources.delete_rings()  
	for electrons in current_element.electron_distribution:
		energy_sources.ring_add(electrons)  
