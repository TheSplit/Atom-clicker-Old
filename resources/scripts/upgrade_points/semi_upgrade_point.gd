class_name SemiUpgradePoint
extends UpgradePoint

@export var max_delay: float = 60
@export var max_duration: float = 4
@export var autoclick_delay: float = 0.5
@export var sprite_frames: SpriteFrames
@export var particle_texture: Texture2D
var scene: PackedScene = load("res://resources/scenes/generator_scenes/semi_generator.tscn")
