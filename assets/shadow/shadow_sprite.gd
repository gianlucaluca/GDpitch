@tool
extends Sprite2D

@onready var _forty_five = preload("res://assets/shadow/textures/forty_five.png")

func _process(_delta):
	if not Engine.is_editor_hint():
		texture = _forty_five
