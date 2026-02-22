class_name MoveUI
extends Control

signal move_selected(move: Move)

var _buttons: Array[Button] = []


## Called by Game.start_turn() — rebuilds the button list for this team.
func show_moves(team: Team, moves: Array[Move]) -> void:
	_clear()
	for move in moves:
		var btn := Button.new()
		btn.text = move.display_name          ## assumes Move has a display_name property
		btn.modulate = team.color if team.color else Color.WHITE
		btn.pressed.connect(_on_move_pressed.bind(move))
		add_child(btn)
		_buttons.append(btn)
	visible = true


func hide_moves() -> void:
	_clear()
	visible = false


func _clear() -> void:
	for btn in _buttons:
		btn.queue_free()
	_buttons.clear()


func _on_move_pressed(move: Move) -> void:
	move_selected.emit(move)
