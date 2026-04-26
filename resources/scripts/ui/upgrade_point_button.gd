class_name UpgradePointButton
extends Button

@export var price_label: Label
@export var tooltip: PackedScene
var price := 100
var upgrade_point: UpgradePoint
var unlocked: bool
var tooltip_instance

signal upgrade_bought(button)

func buy(atom):
	upgrade_bought.emit(self)
	atom.add_to_score(-price)
	atom.add_to_exp(price/2)
	if upgrade_point is ActiveUpgradePoint:
		atom.add_active_generator(upgrade_point)
	elif upgrade_point is PassiveUpgradePoint:
		atom.add_passive_generator(upgrade_point)
	elif upgrade_point is SemiUpgradePoint:
		atom.add_semi_generator(upgrade_point)
	elif upgrade_point is RandomUpgradePoint:
		atom.add_random_generator(upgrade_point)

func try_buy():
	if unlocked:
		var atom = get_tree().get_nodes_in_group("atom")[0]
		if atom.score >= price:
			buy(atom)

func _ready() -> void:
	price_label.text = str(price)

func _on_pressed() -> void:
	try_buy()
	
func _on_mouse_entered() -> void:
	tooltip_instance = tooltip.instantiate()
	tooltip_instance.change_data(upgrade_point.title, upgrade_point.price, upgrade_point.description)
	tooltip_instance.change_position(Vector2(global_position.x - 450, global_position.y + 30))
	add_child(tooltip_instance)

func _on_mouse_exited() -> void:
	tooltip_instance.queue_free()
