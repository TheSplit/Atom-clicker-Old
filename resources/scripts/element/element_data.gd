class_name ElementData
extends Resource

@export var symbol: String = "H"
@export var element_name: String = "Hydrogen"
@export var color: Color = Color(49, 87, 136)
@export var proton_amount: int = 1
@export var neutron_amount: int = 0

var _electron_amount: int = 1  
var electron_distribution: Array = []
@export var exp_threshold: int
@export var electron_amount: int:
	set(value):
		_electron_amount = value
		update_electron_distribution() 
	get:
		return _electron_amount

func update_electron_distribution() -> void:
	electron_distribution = get_electron_distribution()

func get_ring_amount() -> int:
	if _electron_amount <= 0:
		return 1
	var electrons = _electron_amount
	var shells = 0
	var max_per_shell = [2, 8, 18, 32, 50, 72]

	for max_e in max_per_shell:
		if electrons > 0:
			shells += 1
			electrons -= max_e
		else:
			break

	return shells

func get_electron_distribution() -> Array:
	var electrons = _electron_amount
	var shells = []
	var max_per_shell = [2, 8, 18, 32, 50, 72]
	for max_e in max_per_shell:
		if electrons > 0:
			var electrons_in_shell = min(electrons, max_e)
			shells.append(electrons_in_shell)
			electrons -= electrons_in_shell
		else:
			break
	return shells
