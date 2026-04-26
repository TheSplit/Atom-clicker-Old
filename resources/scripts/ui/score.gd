extends Label

var score = 0

func _ready() -> void:
	update_score(0)

func update_score(value):
	text = "Energy: " + str(int(value))
	
func add_score(amount):
	score += amount
	update_score(score)

func change_score(amount):
	score = amount
	update_score(score)
