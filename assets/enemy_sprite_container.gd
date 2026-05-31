class_name ScaledContainer
extends Node2D


@export var target_size: Vector2 = Vector2(128, 128)


func _ready() -> void:
	fit_child()


func fit_child() -> void:
	# get the first child that has a texture
	for child in get_children():
		if child is Sprite2D or child is AnimatedSprite2D:
			var texture_size := (child as Sprite2D).get_rect().size
			if texture_size == Vector2.ZERO:
				return
			var scale_x := target_size.x / texture_size.x
			var scale_y := target_size.y / texture_size.y
			# use the smaller scale to preserve aspect ratio
			var uniform_scale := minf(scale_x, scale_y)
			child.scale = Vector2(uniform_scale, uniform_scale)
			return
