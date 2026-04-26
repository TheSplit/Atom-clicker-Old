extends Node2D

@export var delay_timer: Timer
@export var duration_timer: Timer
@export var click_timer: Timer
var data: SemiUpgradePoint
var current_particle_texture: Texture2D
var current_cursor_spriteframes: SpriteFrames
@onready var core = get_tree().get_nodes_in_group("atom_core")[0]

func change_cursor_animation(animation_name: SpriteFrames):
	var sprite_frames = data.sprite_frames
	Cursor.change_cursor_animation(sprite_frames)
	
func emit_particles():
	var particles = data.particle_texture
	if particles:
		Cursor.change_particles_texture(particles)
		Cursor.start_emitting_particles()

func _ready() -> void:
	delay_timer.wait_time = data.max_delay
	duration_timer.wait_time = data.max_duration
	click_timer.wait_time = data.autoclick_delay

func _on_duration_timeout() -> void:
	Cursor.reset_cursor()
	Cursor.stop_emitting_particles()
	delay_timer.start()
	click_timer.stop()

func _on_delay_timeout() -> void:
	change_cursor_animation(data.sprite_frames)
	emit_particles()
	duration_timer.start()
	click_timer.start()
		
func _on_click_timeout() -> void:
	var pretender_event = InputEventMouseButton.new()
	pretender_event.button_index = 1
	pretender_event.pressed = true
	pretender_event.position = get_global_mouse_position()
	core.handle_click(pretender_event)
	
