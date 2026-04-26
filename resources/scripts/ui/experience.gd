extends Label

var experience = 0

func _ready() -> void:
	update_score(0)

func update_score(value):
	text = "Exp: " + str(int(value))
	
func add_score(amount):
	experience += amount
	update_score(experience)

func change_score(amount):
	experience = amount
	update_score(experience)
