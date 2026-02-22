class_name MoveToken
extends Move

@export var radius: int = 2
@export var token_group: StringName = &"power_token"

var _token: PowerToken = null


func activate(game: Game) -> void:
	_token = _find_token(game)
	_token.unlock(
		func(coords: Vector2i) -> bool: return is_valid_target(game, coords),
		func(pos: Vector2) -> Vector2i: return game.board.local_to_map(pos),
		func(coords: Vector2i) -> Vector2: return game.board.map_to_local(coords),
	)
	_token.move_completed.connect(_on_token_placed)
	_token.move_canceled.connect(_on_token_canceled)


func deactivate(game: Game) -> void:
	if _token == null:
		return
	_disconnect_token()
	_token.lock()
	_token = null

func get_highlights(game: Game) -> Array[Vector2i]:
	return HexMath.hexes_in_radius(_token.origin_coords, radius)

func is_valid_target(_game: Game, target: Vector2i) -> bool:
	var dist := HexMath.distance(_token.origin_coords, target)
	return dist > 0 and dist <= radius

func execute(_game: Game) -> void:
	print("attempting to place at location!")


## Token signal handlers
func _on_token_placed(_tkn: PowerToken, coords: Vector2i) -> void:
	_disconnect_token()
	_token = null
	resolved.emit(coords)

func _on_token_canceled(_tkn: PowerToken) -> void:
	_disconnect_token()
	_token.change_state(PowerToken.State.LOCKED)
	_token = null
	canceled.emit()

## Helpers
func _find_token(game: Game) -> PowerToken:
	var tokens := game.get_tree().get_nodes_in_group(token_group)
	return tokens[0] as PowerToken if tokens.size() > 0 else null


func _disconnect_token() -> void:
	if _token == null:
		return
	if _token.move_completed.is_connected(_on_token_placed):
		_token.move_completed.disconnect(_on_token_placed)
	if _token.move_canceled.is_connected(_on_token_canceled):
		_token.move_canceled.disconnect(_on_token_canceled)
