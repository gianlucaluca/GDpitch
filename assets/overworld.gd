extends Node2D

const BattleScene = preload("res://assets/battle.tscn")

var _battle_instance: Combat = null
var _player_instance: PlayerMath25D
var _player_data: PlayerData
var _current_enemy: Node = null
var _battle_ending := false


func _ready() -> void:
	print("overworld ready called")
	_player_instance = $Player25D/PlayerMath25D  # adjust to match your player node name
	
	for enemy in $Enemies.get_children():
		var enemy_data := enemy.get_node("EnemyData")
		if not enemy_data.contact_made.is_connected(_on_enemy_contacted):
			enemy_data.contact_made.connect(_on_enemy_contacted)


func _on_enemy_contacted(enemy: Node) -> void:
	if _battle_ending:
		return
	_player_data = $Player25D/PlayerData
	_current_enemy = enemy
	_player_instance.set_process_unhandled_input(false)
	get_tree().paused = true  # pause everything
	await TransitionLayer.fade_out()
	_battle_instance = BattleScene.instantiate()
	add_child(_battle_instance)
	_battle_instance.finished.connect(_on_battle_finished)
	_battle_instance.begin(enemy, _player_data)
	await TransitionLayer.fade_in()	

func _on_battle_finished(player_won: bool) -> void:
	if _battle_ending:
		return
	_battle_ending = true
	await TransitionLayer.fade_out()
	_battle_instance.finished.disconnect(_on_battle_finished)
	_player_data.curr_hp = _battle_instance.battle_manager.player_hp
	_battle_instance.free()
	_battle_instance = null
	if player_won:
		var defeated_enemy := _current_enemy.get_parent()
		_current_enemy = null
		defeated_enemy.visible = false
		defeated_enemy.get_parent().remove_child(defeated_enemy)
		defeated_enemy.free()
		print("won! nice work")
	else:
		print("yikers")
		_current_enemy = null
	get_tree().paused = false  # unpause
	await TransitionLayer.fade_in()
	
	
	_player_instance.set_process_unhandled_input(true)
	_battle_ending = false
	
	if not player_won:
		get_tree().reload_current_scene()


func _on_item_data_picked_up(item: ItemData) -> void:
	$Player25D/PlayerData.max_hp += item.amountHealed
	$Player25D/PlayerData.curr_hp = $Player25D/PlayerData.max_hp
	print("item collected")
