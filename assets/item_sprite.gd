extends Sprite2D

@onready var _closed = preload("res://assets/nonfreeImages/dtchest.png")
@onready var _open = preload("res://assets/nonfreeImages/OPEN_dtchest.png")

func _on_item_data_picked_up(item: Variant) -> void:
	set_texture(_open)
