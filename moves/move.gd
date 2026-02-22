class_name Move
extends Resource

@export var display_name: String = "Generic Move"
@export var description: String = "for any team"

signal resolved(target_coords: Vector2i)
signal canceled()


func activate(game: Game) -> void:
	pass  # subclass sets up whatever interaction it needs

func deactivate(game: Game) -> void:
	pass  # subclass tears down signals, resets tokens

# What to show the player when previewing this move
func get_highlights(_game: Game) -> Array[Vector2i]:
	return []

# Do the thing
func execute(_game: Game) -> void:
	pass
