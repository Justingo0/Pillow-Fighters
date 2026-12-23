extends Area2D

var contact

var tween:Tween

func _process(_delta: float) -> void:
	if not contact: return
	contact.position = contact.position.lerp(Vector2.ZERO, 0.1)

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		contact = body
		body.state = body.states.dead
		body.position = body.position.lerp(Vector2.ZERO, 0.1)
		await get_tree().create_timer(0.4).timeout
		contact.state = contact.states.idle
		contact = null
