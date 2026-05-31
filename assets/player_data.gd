class_name PlayerData
extends Node


@export var max_hp: float = 100.0
var curr_hp: float = max_hp
@export var base_attack: float = 10.0
@export var base_defense: float = 0.0

func modify_hp(amount: float) -> void:
	max_hp += amount
	curr_hp = max_hp
	
func modify_attack(amount: float) -> void:
	base_attack += amount
func modify_defense(amount: float) -> void:
	base_defense += amount
