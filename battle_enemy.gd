extends Node
class_name Enemy

@export var battle_words: Array[String] = ["FLAME", "STORM", "BLADE"]
@export var max_hp: float = 100.0
@export var attack_damage: float = 20.0

var _word_index := 0

var battle_word: String:
	get: return battle_words[_word_index] if _word_index < battle_words.size() else ""

func next_word() -> String:
	_word_index += 1
	return battle_word
