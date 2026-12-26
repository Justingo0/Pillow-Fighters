extends Node2D

func _ready() -> void:
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color.TRANSPARENT, 1)
	tween.play()
	tween.finished.connect(func(): queue_free())
