extends Node2D

const BattleScene = preload("res://assets/battle.tscn")

var _battle_instance: Combat = null
var _player_instance: PlayerMath25D
var _player_data: PlayerData
var _defeated_enemy: Node = null


func _ready() -> void:
	_player_instance = $Player25D/PlayerMath25D  # adjust to match your player node name
	
	for enemy in $Enemies.get_children():
		enemy.get_node("EnemyData").contact_made.connect(_on_enemy_contacted)


func _on_enemy_contacted(enemy: Node) -> void:
	_player_data = $Player25D/PlayerData
	_player_instance.set_process_unhandled_input(false)
	get_tree().paused = true  # pause everything
	await TransitionLayer.fade_out()
	_battle_instance = BattleScene.instantiate()
	add_child(_battle_instance)
	_battle_instance.finished.connect(_on_battle_finished)
	_defeated_enemy = enemy
	_battle_instance.begin(enemy, _player_data)
	await TransitionLayer.fade_in()	

func _on_battle_finished(player_won: bool) -> void:
	await TransitionLayer.fade_out()
	_battle_instance.queue_free()
	_player_data.curr_hp = _battle_instance.battle_manager.player_hp
	_battle_instance = null
	get_tree().paused = false  # unpause
	if player_won:
		print("won! nice work")
		_defeated_enemy.emit_signal("was_defeated")
	else:
		print("yikers")
	await TransitionLayer.fade_in()
	
	_player_instance.set_process_unhandled_input(true)


func _on_item_data_picked_up(item: Variant) -> void:
	$Player25D/PlayerData.max_hp += 50
	$Player25D/PlayerData.curr_hp = $Player25D/PlayerData.max_hp
	print("+50 hp")
