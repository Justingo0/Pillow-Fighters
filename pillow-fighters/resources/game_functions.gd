extends Node
class_name GameFunctions

static func get_shake_pos(magnitude, initial_position) -> Vector2:
	var random_offset = Vector2(randf_range(-magnitude, magnitude), randf_range(-magnitude, magnitude))
	return initial_position + random_offset
