extends CanvasLayer

@export var score: Label
@export var element: Element
@export var element_label: Label
@export var exp: Label
@onready var atom = get_tree().get_nodes_in_group("atom")[0]

func add_score(value):
	score.add_score(value)
	
func change_score(value):
	score.change_score(value)

func _ready() -> void:
	atom.add_score.connect(add_score)
	atom.change_score.connect(add_score)
	atom.add_exp.connect(add_exp)

func change_element(element_data: ElementData):
	element.data = element_data
	element_label.text = element_data.element_name 
	element.update()
	
func add_exp(amount):
	exp.add_score(amount)
