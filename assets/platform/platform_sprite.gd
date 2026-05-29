@tool
extends Sprite2D

@onready var _forty_five = preload("res://assets/platform/textures/forty_five.png")

func _process(_delta):
	texture = _forty_five


#func set_view_mode(view_mode_index):
	#match view_mode_index:
		#0: # 45 Degrees
			#texture = _forty_five
