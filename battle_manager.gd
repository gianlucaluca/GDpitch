class_name BattleManager
extends Node

const BASE_DAMAGE := 50.0

@export var wordle_manager: WordleManager
@export var wordle_ui: WordleBattleUI

var enemy: EnemyData
var player_hp : float = 0
var player_max : float = 0
var enemy_hp := 100.0
var enemy_max := 100.0

signal battle_ended(player_won: bool)


func _ready() -> void:
	wordle_manager.guess_evaluated.connect(_on_guess_evaluated)
	wordle_manager.word_solved.connect(_on_word_solved)
	wordle_manager.out_of_guesses.connect(_on_out_of_guesses)


func start_battle(new_enemy: EnemyData, player: PlayerData) -> void:
	enemy = new_enemy
	enemy_hp = enemy.max_hp
	enemy_max = enemy.max_hp
	
	player_max = player.max_hp
	player_hp = player.curr_hp
	
	_start_word(enemy.next_word())


func _start_word(word: String) -> void:
	wordle_manager.start(word, enemy)
	wordle_ui.setup()
	wordle_ui.reset()
	wordle_ui.set_prompt(enemy.get_prompt(word))
	wordle_ui.update_hud(enemy_hp, enemy_max, player_hp, player_max)


func _on_guess_evaluated(_results: Array) -> void:
	var greens := wordle_manager.count_greens()
	var damage := (float(greens) / wordle_manager.word_length) * BASE_DAMAGE
	enemy_hp = maxf(enemy_hp - damage, 0.0)
	wordle_ui.update_hud(enemy_hp, enemy_max, player_hp, player_max)
	wordle_ui.show_banner("You dealt %.0f damage!" % damage)

	if enemy_hp <= 0.0:
		await get_tree().create_timer(0.8).timeout
		battle_ended.emit(true)
		return

	await get_tree().create_timer(0.8).timeout
	_enemy_turn()


func _enemy_turn() -> void:
	var pos := wordle_manager.enemy_reveal(enemy.reveal_strategy)

	if pos == -1:
		return

	var letter := wordle_manager.secret_word[pos]
	player_hp = maxf(player_hp - enemy.reveal_damage, 0.0)
	wordle_ui.show_enemy_reveal(pos, letter, enemy.reveal_damage)
	wordle_ui.update_hud(enemy_hp, enemy_max, player_hp, player_max)

	if player_hp <= 0.0:
		await get_tree().create_timer(3).timeout
		wordle_ui.show_banner("You lost...")
		battle_ended.emit(false)
	wordle_ui.unlock_input()


func _on_word_solved() -> void:
	wordle_ui.show_banner("Word solved! Moving on...")
	await get_tree().create_timer(2).timeout
	var next := enemy.next_word()
	if next.is_empty():
		battle_ended.emit(true)
	else:
		_start_word(next)


func _on_out_of_guesses() -> void:
	wordle_ui.show_banner("Out of guesses!")
	await get_tree().create_timer(2).timeout
	var next := enemy.next_word()
	if next.is_empty():
		battle_ended.emit(enemy_hp <= 0.0)
	else:
		_start_word(next)
