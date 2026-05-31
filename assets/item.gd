class_name ItemData
extends Node

signal picked_up(item)

@export var amountHealed: float
@export_multiline  var message: String

func _ready() -> void:
	$"../StaticBody3D/Area3D".body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		picked_up.emit(self)
		queue_free()
		
