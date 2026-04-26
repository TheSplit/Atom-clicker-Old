class_name Upgrade
extends Control

@export var upgrade_name: String = "Sample name"
@export var lock_icon: Texture2D = load("res://resources/sprites/UI/lock_icon.jpg")
@export var upgrades: Array[UpgradePoint]
@export var upgrade_point_button: PackedScene
@export var upgrade_point_colorrect: PackedScene
@export var button_container: Node
@export var label: Label
var current_unlocked_upgrades := 1
@onready var buttons = []

func update_unlocked():
	var upgrade_amount = len(upgrades)
	for button in buttons:
		button.unlocked = true
	for x in range(upgrade_amount - current_unlocked_upgrades):
		buttons[current_unlocked_upgrades + x].icon = lock_icon
		buttons[current_unlocked_upgrades + x].unlocked = false

func unlock_upgrade(index):
	print(index)
	var upgrade = upgrades[index]
	buttons[index].icon = upgrade.icon
	buttons[index].unlocked = true
	
func setup_buttons():
	for i in range(upgrades.size()):
		var upgrade_point_button_instance = upgrade_point_button.instantiate()
		var upgrade_point_colorrect_instance = upgrade_point_colorrect.instantiate()
		buttons.append(upgrade_point_button_instance)
		upgrade_point_button_instance.icon = upgrades[i].icon
		upgrade_point_button_instance.price = upgrades[i].price
		upgrade_point_button_instance.upgrade_point = upgrades[i]
		button_container.add_child(upgrade_point_button_instance)
		if i != upgrades.size() - 1:
			button_container.add_child(upgrade_point_colorrect_instance)

func _ready() -> void:
	label.text = upgrade_name
	setup_buttons()
	update_unlocked()
	for button in button_container.get_children():
		if button is Button:
			button.upgrade_bought.connect(_button_bought)

func _button_bought(button):
	var index = buttons.find(button) + 1
	if buttons.size() > index:
		unlock_upgrade(index)
