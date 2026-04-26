class_name PassiveUpgradePoint
extends UpgradePoint

@export var delay: float = 60
@export var value: int
@export var impact_frame := 0
@export var sprite_frames: SpriteFrames
var scene: PackedScene = load("res://resources/scenes/generator_scenes/passive_generator.tscn")
