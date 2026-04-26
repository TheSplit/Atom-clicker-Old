extends CanvasLayer


@export var point_title_label: Node
@export var point_price_label: Node
@export var point_desc_label: Node
@export var tooltip_container: PanelContainer

func change_data(title, price, desc):
	if title and price and desc:
		point_title_label.text = title
		point_price_label.text = str(price) + " E"
		point_desc_label.text = desc

func change_position(pos: Vector2):
	tooltip_container.position = pos
