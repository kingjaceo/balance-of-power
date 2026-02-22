class_name Team
extends Resource

@export var id: int
@export var team_name: String
@export var color: Color
@export var available_moves: Array[Move] = []
var tokens: Array[PowerToken] = []
