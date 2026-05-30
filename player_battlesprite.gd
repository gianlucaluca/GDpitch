@tool
extends Sprite2D

@onready var _stand = preload("res://assets/player/textures/stand.png")
# leftover value for animation, reuse later?
#const FRAMERATE = 15

## Sprite script in battle. Currently static
var _direction := 0
var _progress := 0.0

func _ready():
	hframes = 1
	texture = _stand
	_progress = 0
	frame = _direction
	texture = _stand
	frame = 1
	flip_h = true


#func _process(delta):
	#if Engine.is_editor_hint():
		#return # Don't run this in the editor.

	
