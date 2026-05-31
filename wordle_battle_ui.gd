class_name WordleBattleUI
extends CanvasLayer

var WORD_LENGTH : int
var MAX_GUESSES : int

# Tile colors
const COLOR_CORRECT  := Color("1D9E75")
const COLOR_PRESENT  := Color("BA7517")
const COLOR_ABSENT   := Color("444441")
const COLOR_EMPTY    := Color("1e1e1e")
const COLOR_FILLED   := Color("2e2e2e")

@onready var tile_grid: GridContainer = $Root/TileGrid
@onready var banner: Label            = $Root/Banner
@onready var enemy_hp_bar: ProgressBar = $EnemyHPBar
@onready var player_hp_bar: ProgressBar = $PlayerHPBar

@export var wordle_manager: WordleManager
@export var enemy_sprite: Sprite2D

var _input_locked := false

# [row][col] → Panel node
var tiles: Array[Array] = []
# letter → Button node
var key_buttons: Dictionary = {}


func reset() -> void:
	for r in MAX_GUESSES:
		for c in WORD_LENGTH:
			_get_tile_label(tiles[r][c]).text = ""
			_set_tile_color(tiles[r][c], COLOR_EMPTY)
	for btn in key_buttons.values():
		btn.modulate = Color.WHITE
	banner.text = "Guess the word to deal damage"

func _ready() -> void:
	# causes errors
	#focus_mode = Control.FOCUS_ALL
	#$Root.grab_focus()
	wordle_manager.guess_evaluated.connect(_on_guess_evaluated)
	set_process_unhandled_key_input(true)

func setup() -> void:
	_input_locked = true
	WORD_LENGTH = wordle_manager.word_length
	MAX_GUESSES = wordle_manager.max_guesses
	for child in tile_grid.get_children():
		child.queue_free()
	tiles.clear()
	_build_tile_grid()
	
	await get_tree().process_frame  # wait for layout to settle
	
	#background wordle box texture (transparent black box for now)
	var bg := $TextBG
	bg.position = $Root.position
	bg.size = $Root.size
	enemy_sprite.set_texture(wordle_manager.enemy_sprite.get_texture())
	$Decorations/Enemy.fit_child()
	_input_locked = false

# ── Input ────────────────────────────────────────────────

func _unhandled_key_input(event: InputEvent) -> void:
	if _input_locked:
		return
	if not event is InputEventKey or not event.pressed:
		return
	if event.keycode == KEY_ENTER:
		_submit()
	elif event.keycode == KEY_BACKSPACE:
		wordle_manager.delete_letter()
		_sync_current_row()
	elif event.unicode >= 65 and event.unicode <= 90:  # A-Z
		wordle_manager.add_letter(char(event.unicode))
		_sync_current_row()
	elif event.unicode >= 97 and event.unicode <= 122:  # a-z
		wordle_manager.add_letter(char(event.unicode).to_upper())
		_sync_current_row()


func _on_key_pressed(letter: String) -> void:
	if letter == "⌫":
		wordle_manager.delete_letter()
		_sync_current_row()
	elif letter == "ENT":
		_submit()
	else:
		wordle_manager.add_letter(letter)
		_sync_current_row()


func _submit() -> void:
	_input_locked = true
	var ok := wordle_manager.submit_guess()
	if not ok:
		_shake_row(wordle_manager.current_row)
		_input_locked = false

func unlock_input() -> void:
	_input_locked = false


# ── Tile building ────────────────────────────────────────

func _build_tile_grid() -> void:
	tile_grid.columns = WORD_LENGTH
	for r in MAX_GUESSES:
		var row_arr: Array = []
		for c in WORD_LENGTH:
			var panel := _make_tile()
			tile_grid.add_child(panel)
			row_arr.append(panel)
		tiles.append(row_arr)

func set_prompt(text: String) -> void:
	$Root/Prompt.text = text

func _make_tile() -> Panel:
	var panel := Panel.new()
	panel.custom_minimum_size = Vector2(56, 56)
	_set_tile_color(panel, COLOR_EMPTY)

	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.add_theme_font_size_override("font_size", 22)
	panel.add_child(label)
	return panel


func _set_tile_color(panel: Panel, color: Color) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left    = 6
	style.corner_radius_top_right   = 6
	style.corner_radius_bottom_left = 6
	style.corner_radius_bottom_right = 6
	panel.add_theme_stylebox_override("panel", style)

func show_banner(text: String) -> void:
	banner.text = text

func _get_tile_label(panel: Panel) -> Label:
	return panel.get_child(0) as Label

func _make_key(letter: String) -> Button:
	var btn := Button.new()
	btn.text = letter
	var key_width := 52 if letter.length() > 1 else 36
	btn.custom_minimum_size = Vector2(key_width, 42)
	btn.pressed.connect(_on_key_pressed.bind(letter))
	return btn


# ── Sync & reveal ────────────────────────────────────────

func _sync_current_row() -> void:
	var r: int = wordle_manager.current_row
	if r >= tiles.size():
		return
	var guess: Array = wordle_manager.current_guess
	for c in WORD_LENGTH:
		var lbl := _get_tile_label(tiles[r][c])
		lbl.text = guess[c] if c < guess.size() else ""
		var col := COLOR_FILLED if c < guess.size() else COLOR_EMPTY
		_set_tile_color(tiles[r][c], col)


func _on_guess_evaluated(results: Array) -> void:
	_input_locked = true
	# results is Array[WordleManager.LetterResult], already committed to manager
	var r : int = wordle_manager.current_row - 1
	var guess := wordle_manager.guesses[r]

	for c in WORD_LENGTH:
		var delay := c * 0.08
		var panel : Panel = tiles[r][c]
		var result : int = results[c]
		# Flip animation: scale down on X, swap color, scale back up
		var tween := create_tween()
		tween.tween_interval(delay)
		tween.tween_property(panel, "scale", Vector2(0.0, 1.0), 0.08)
		tween.tween_callback(func():
			match result:
				WordleManager.LetterResult.CORRECT: _set_tile_color(panel, COLOR_CORRECT)
				WordleManager.LetterResult.PRESENT: _set_tile_color(panel, COLOR_PRESENT)
				WordleManager.LetterResult.ABSENT:  _set_tile_color(panel, COLOR_ABSENT)
			_get_tile_label(panel).text = guess[c]
		)
		tween.tween_property(panel, "scale", Vector2(1.0, 1.0), 0.08)

		# Update key color (correct > present > absent priority)
		var letter := guess[c]
		_update_key_color(letter, result)


func _update_key_color(letter: String, result: WordleManager.LetterResult) -> void:
	if not key_buttons.has(letter):
		return
	var btn: Button = key_buttons[letter]
	# Don't downgrade a correct key to present/absent
	match result:
		WordleManager.LetterResult.CORRECT:
			btn.modulate = COLOR_CORRECT
		WordleManager.LetterResult.PRESENT:
			if btn.modulate != COLOR_CORRECT:
				btn.modulate = COLOR_PRESENT
		WordleManager.LetterResult.ABSENT:
			if btn.modulate == Color.WHITE:
				btn.modulate = COLOR_ABSENT


func _on_wordle_ended(success: bool, score: float, damage: float) -> void:
	if success:
		banner.text = "Hit! %.0f damage dealt (%.0f%% score)" % [damage, score * 100]
	else:
		banner.text = "Missed — only %.0f damage. Word was %s." % [damage, wordle_manager.secret_word]


func _shake_row(r: int) -> void:
	for panel in tiles[r]:
		var tween := create_tween()
		tween.tween_property(panel, "position:x", panel.position.x - 5, 0.05)
		tween.tween_property(panel, "position:x", panel.position.x + 5, 0.05)
		tween.tween_property(panel, "position:x", panel.position.x, 0.05)


# ── HUD ─────────────────────────────────────────────────

func update_hud(enemy_hp: float, enemy_max: float, player_hp: float, player_max: float) -> void:
	enemy_hp_bar.max_value = enemy_max
	enemy_hp_bar.value = enemy_hp
	player_hp_bar.max_value = player_max
	player_hp_bar.value = player_hp
	
func show_enemy_reveal(pos: int, letter: String, damage: float) -> void:
	show_banner("Enemy reveals '%s' and deals %.0f damage!" % [letter, damage])
	for r in MAX_GUESSES:
		var panel: Panel = tiles[r][pos]
		if _get_tile_label(panel).text == "":
			_set_tile_color(panel, Color("2a3a2a"))
			break
	
