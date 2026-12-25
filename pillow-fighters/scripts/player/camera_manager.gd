extends Camera2D

@export var target:CharacterBody2D

func _process(_delta: float) -> void:
	if target:
		global_position = target.global_position
