extends Camera2D

@export var target:CharacterBody2D

func _ready() -> void:
	NetworkHandler.on_disconnect.connect(func():
		target = null
		global_position = Vector2.ZERO)

func _process(_delta: float) -> void:
	if target:
		global_position = target.global_position
