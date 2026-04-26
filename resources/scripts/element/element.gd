class_name Element
extends Control

@export var data: ElementData
@export var border: TextureRect
@export var element_name_label: Label
@export var symbol_label: Label
@export var number_label: Label

func update():
	element_name_label.text = data.element_name
	symbol_label.text = data.symbol
	number_label.text = str(data.proton_amount)
	border.material.set_shader_parameter("tint_color", data.color)  
	border.material.set_shader_parameter("intensity", 1.0) 

func _ready() -> void:
	update()
