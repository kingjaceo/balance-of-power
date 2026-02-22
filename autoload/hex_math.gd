extends Node


static func offset_to_cube(hex: Vector2i) -> Vector3i:
	var q := hex.x - (hex.y - (hex.y & 1)) / 2
	var r := hex.y
	return Vector3i(q, r, -q - r)


static func cube_to_offset(cube: Vector3i) -> Vector2i:
	var col := cube.x + (cube.y - (cube.y & 1)) / 2
	return Vector2i(col, cube.y)


static func distance(a: Vector2i, b: Vector2i) -> int:
	var ac := offset_to_cube(a)
	var bc := offset_to_cube(b)
	return (abs(ac.x - bc.x) + abs(ac.y - bc.y) + abs(ac.z - bc.z)) / 2


static func neighbors(hex: Vector2i) -> Array[Vector2i]:
	return hexes_in_radius(hex, 1)


static func hexes_in_radius(center: Vector2i, radius: int) -> Array[Vector2i]:
	var results: Array[Vector2i] = []
	var cc := offset_to_cube(center)
	for q in range(-radius, radius + 1):
		for r in range(max(-radius, -q - radius), min(radius, -q + radius) + 1):
			var s := -q - r
			var offset := cube_to_offset(Vector3i(cc.x + q, cc.y + r, cc.z + s))
			if offset != center:
				results.append(offset)
	return results
