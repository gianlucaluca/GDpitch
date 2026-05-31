class_name WordleManager
extends Node

var word_length : int
var max_guesses : int
var enemy_sprite : Sprite2D

enum LetterResult { ABSENT, PRESENT, CORRECT }

var secret_word: String = ""
var guesses: Array[String] = []
var current_guess: Array[String] = []
var current_row: int:
	get: return guesses.size()
var revealed_positions: Array[int] = []
var is_solved := false

signal guess_evaluated(results: Array)
signal word_solved()
signal out_of_guesses()


func start(word: String, enemy: EnemyData) -> void:
	word_length = enemy.num_chars
	max_guesses = enemy.num_guesses
	enemy_sprite = enemy.battle_sprite
	secret_word = word.to_upper()
	guesses.clear()
	current_guess.clear()
	revealed_positions.clear()
	is_solved = false


func add_letter(letter: String) -> void:
	if current_guess.size() < word_length and not is_solved:
		current_guess.append(letter)


func delete_letter() -> void:
	if current_guess.size() > 0:
		current_guess.pop_back()


func submit_guess() -> bool:
	if current_guess.size() != word_length or is_solved:
		return false

	var guess := "".join(current_guess)
	guesses.append(guess)
	current_guess.clear()

	var results := evaluate(guess)
	guess_evaluated.emit(results)

	if guess == secret_word:
		is_solved = true
		word_solved.emit()
	elif guesses.size() >= max_guesses:
		out_of_guesses.emit()

	return true


func evaluate(guess: String) -> Array:
	var results: Array = []
	results.resize(word_length)
	results.fill(LetterResult.ABSENT)

	var unmatched := {}
	for i in word_length:
		if guess[i] != secret_word[i]:
			unmatched[secret_word[i]] = unmatched.get(secret_word[i], 0) + 1

	for i in word_length:
		if guess[i] == secret_word[i]:
			results[i] = LetterResult.CORRECT

	for i in word_length:
		if results[i] == LetterResult.CORRECT:
			continue
		if unmatched.get(guess[i], 0) > 0:
			results[i] = LetterResult.PRESENT
			unmatched[guess[i]] -= 1

	return results


func count_greens() -> int:
	if guesses.is_empty():
		return 0
	var last : String = guesses.back()
	var count := 0
	for i in word_length:
		if last[i] == secret_word[i]:
			count += 1
	return count


func enemy_reveal(strategy_positions: Array[int]) -> int:
	var unrevealed: Array[int] = []
	for i in word_length:
		if not revealed_positions.has(i):
			unrevealed.append(i)

	if unrevealed.is_empty():
		return -1

	for pos in strategy_positions:
		if unrevealed.has(pos):
			revealed_positions.append(pos)
			return pos

	var pos := unrevealed[0]
	revealed_positions.append(pos)
	return pos
