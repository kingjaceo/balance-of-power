class_name Game
extends Node2D

## Turn flow
enum TurnState { CHOOSING_MOVE, EXECUTING_MOVE }

@export var teams: Array[Team] = []

@onready var highlights: HighlightLayer = $Highlights
@onready var board: TileMapLayer = $GameBoard
@onready var move_ui: MoveUI = $UILayer/MoveUI

var current_team_index: int = 0
var current_team: Team:
	get: return teams[current_team_index]

var selected_move: Move = null
var turn_state: TurnState = TurnState.CHOOSING_MOVE

signal turn_started(team: Team)
signal turn_ended(team: Team)


func _ready() -> void:
	assert(teams.size() > 0, "Game needs at least one team")
	move_ui.move_selected.connect(_on_move_selected)
	start_turn()


## Turn lifecycle
func start_turn() -> void:
	selected_move = null
	turn_state = TurnState.CHOOSING_MOVE
	move_ui.show_moves(current_team, current_team.available_moves)
	turn_started.emit(current_team)


func advance_turn() -> void:
	turn_ended.emit(current_team)
	highlights.clear_all()
	current_team_index = (current_team_index + 1) % teams.size()
	start_turn()


## Player actions
func _on_move_selected(move: Move) -> void:
	# If a move was already active, tear it down first so the player
	# can click a different move button without finishing the current one.
	if selected_move != null:
		_cancel_current_move()

	selected_move = move
	turn_state = TurnState.EXECUTING_MOVE

	move.resolved.connect(_on_move_resolved, CONNECT_ONE_SHOT)
	move.canceled.connect(_on_move_canceled, CONNECT_ONE_SHOT)
	move.activate(self)
	highlights.show_cells(move.get_highlights(self))


func _on_move_resolved(target_coords: Vector2i) -> void:
	_disconnect_move(selected_move)
	selected_move.execute(self)
	selected_move = null
	advance_turn()


func _on_move_canceled() -> void:
	_disconnect_move(selected_move)
	selected_move.deactivate(self)
	highlights.clear_all()
	selected_move = null
	turn_state = TurnState.CHOOSING_MOVE

func _cancel_current_move() -> void:
	_disconnect_move(selected_move)
	selected_move.deactivate(self)
	highlights.clear_all()

func _disconnect_move(move: Move) -> void:
	if move.resolved.is_connected(_on_move_resolved):
		move.resolved.disconnect(_on_move_resolved)
	if move.canceled.is_connected(_on_move_canceled):
		move.canceled.disconnect(_on_move_canceled)


## Convenience
func hexes_in_radius(center: Vector2i, radius: int) -> Array[Vector2i]:
	return HexMath.hexes_in_radius(center, radius)
