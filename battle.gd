class_name Combat
extends Node

@onready var battle_manager: BattleManager = $BattleManager
@onready var wordle_manager: WordleManager = $WordleManager
@onready var wordle_ui: WordleBattleUI = $WordleBattleUI

signal finished(player_won: bool)


func _ready() -> void:
	# Wire up the managers to each other
	process_mode = Node.PROCESS_MODE_ALWAYS
	battle_manager.wordle_manager = wordle_manager
	battle_manager.wordle_ui = wordle_ui
	battle_manager.battle_ended.connect(func(won): emit_signal("finished", won))


func begin(enemy: EnemyData, player: PlayerData) -> void:
	battle_manager.start_battle(enemy, player)
