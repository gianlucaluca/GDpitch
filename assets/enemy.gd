class_name EnemyData
extends Node

signal contact_made(enemy)

@export var battle_words: Array[String] = []
@export var word_prompts: Dictionary = {}
@export var reveal_strategy: Array[int] = [2, 0, 4, 1, 3]
@export var max_hp: float = 100.0
@export var attack_damage: float = 15.0
@export var reveal_damage: float = 10.0

var _word_index := 0


func next_word() -> String:
	if _word_index >= battle_words.size():
		return ""
	var word := battle_words[_word_index]
	_word_index += 1
	return word


func get_prompt(word: String) -> String:
	return word_prompts.get(word, "Guess the word...")
	
func _ready() -> void:
	$"../Area3D".body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		contact_made.emit(self)
