class_name PowerToken
extends Node2D

enum State { LOCKED, UNLOCKED, HOVERED, CLICKED }

## Emitted AFTER the token has already snapped itself into place.
signal move_completed(token: PowerToken, target_coords: Vector2i)
signal move_canceled(token: PowerToken)

@export var color: Color = Color.WHITE
@export var current_state: State = State.LOCKED

var _hover_tween: Tween
var _origin_position: Vector2
var origin_coords: Vector2i:
	get: return _to_coords.call(_origin_position)

## Injected by whatever Move activates this token.
var _can_place: Callable = func(_c: Vector2i) -> bool: return false
var _to_coords: Callable = func(_p: Vector2) -> Vector2i: return Vector2i.ZERO
var _to_snap_pos: Callable = func(_c: Vector2i) -> Vector2: return Vector2.ZERO

func _ready() -> void:
	_origin_position = global_position
	$Sprite2D.modulate = color

## Public API — called by the Move that controls this token
func unlock(can_place: Callable, to_coords: Callable, to_snap_pos: Callable) -> void:
	_can_place = can_place
	_to_coords = to_coords
	_to_snap_pos = to_snap_pos
	_origin_position = global_position
	change_state(State.UNLOCKED)

func lock() -> void:
	_can_place = func(_c: Vector2i) -> bool: return false
	change_state(State.LOCKED)


## State machine
func change_state(new_state: State) -> void:
	if new_state == current_state:
		return
	_exit_state(current_state)
	current_state = new_state
	_enter_state(current_state)

func _enter_state(state: State) -> void:
	match state:
		State.LOCKED:
			$Sprite2D.modulate = Color(0.4, 0.4, 0.4)
		State.UNLOCKED:
			$Sprite2D.modulate = color
		State.HOVERED:
			_hover_tween = create_tween().set_loops(0)
			_hover_tween.tween_property($Sprite2D, "modulate", Color.WHITE, 0.5) \
				.set_trans(Tween.TRANS_SINE)
			_hover_tween.tween_property($Sprite2D, "modulate", color, 0.5) \
				.set_trans(Tween.TRANS_SINE)
		State.CLICKED:
			z_index += 10

func _exit_state(state: State) -> void:
	match state:
		State.HOVERED:
			if _hover_tween:
				_hover_tween.kill()
				_hover_tween = null
			$Sprite2D.modulate = color
		State.CLICKED:
			z_index -= 10


## Input 
func _process(_delta: float) -> void:
	if current_state == State.CLICKED:
		global_position = get_global_mouse_position()

func _unhandled_input(event: InputEvent) -> void:
	if current_state != State.CLICKED:
		return
	if event is InputEventMouseButton and not event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_try_place()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_cancel_move()

## Area2D callbacks
func _on_area_2d_mouse_entered() -> void:
	if current_state == State.UNLOCKED:
		change_state(State.HOVERED)

func _on_area_2d_mouse_exited() -> void:
	if current_state == State.HOVERED:
		change_state(State.UNLOCKED)

func _on_area_2d_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if current_state == State.LOCKED:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if current_state == State.HOVERED:
			change_state(State.CLICKED)


## Placement
func _try_place() -> void:
	var target_coords: Vector2i = _to_coords.call(global_position)
	if _can_place.call(target_coords):
		var snap_pos: Vector2 = _to_snap_pos.call(target_coords)
		global_position = snap_pos
		_origin_position = snap_pos
		change_state(State.LOCKED)
		move_completed.emit(self, target_coords)
	else:
		global_position = _origin_position

func _cancel_move() -> void:
	global_position = _origin_position
	change_state(State.UNLOCKED)
	move_canceled.emit(self)
