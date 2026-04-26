extends Control

@export var timer: Timer
@export var anim: AnimatedSprite2D
@export var margin_container: MarginContainer
@onready var atom = get_tree().get_nodes_in_group("atom")[0]
@export var energy_amount_particle: PackedScene = load("res://resources/scenes/particles/energy_amount_particle.tscn")
var data: PassiveUpgradePoint
var sprite_frames: SpriteFrames
var animation_in_progress = false

signal add_score(value)

func _ready() -> void:
	timer.wait_time = data.delay
	add_score.connect(atom.add_to_score)
	anim.sprite_frames = sprite_frames
	anim.play()

func _add_score(value):
	add_score.emit(value)
	spawn_energy_amount_particles(value)

func _on_timer_timeout() -> void:
	_add_score(data.value)

func get_center():
	var current_frame = anim.sprite_frames.get_frame_texture(anim.animation, anim.frame)
	if current_frame:
		var texture_size = current_frame.get_size()
		return anim.position + texture_size / 2
	else:
		return null
	
func sync_animation_with_timer():
	if not anim or not data or not anim.sprite_frames:
		return

	var animation_name = anim.animation
	var total_frames = anim.sprite_frames.get_frame_count(animation_name)
	var animation_speed = anim.sprite_frames.get_animation_speed(animation_name)
	if animation_speed == 0:
		return
	
	var frame_time = 1.0 / animation_speed
	var impact_time = data.impact_frame * frame_time
	var start_time = timer.wait_time - impact_time
	if start_time < 0:
		start_time = 0
	
	await get_tree().create_timer(start_time).timeout
	anim.play()
	await anim.animation_finished

func spawn_energy_amount_particles(value):
	var center = get_center()
	if center:
		var instance = energy_amount_particle.instantiate()
		instance.change_text(value)
		instance.position = center
		add_child(instance)
		instance.emit_particles()
