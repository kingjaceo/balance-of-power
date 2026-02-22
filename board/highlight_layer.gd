class_name HighlightLayer
extends TileMapLayer

@export var source_id: int = 0
@export var atlas_coords: Vector2i = Vector2i(0, 0)


func show_cells(coords: Array[Vector2i]) -> void:
	clear()
	for coord in coords:
		set_cell(coord, source_id, atlas_coords)


func clear_all() -> void:
	clear()
