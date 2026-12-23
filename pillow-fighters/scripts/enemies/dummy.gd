extends CharacterBody2D

@onready var animator = $Animator

var health = 99999

var knockback_velocity: Vector2 = Vector2.ZERO

enum states {idle, dead}
@export var state = states.idle

func _physics_process(delta: float) -> void:
	knockback_velocity = knockback_velocity.move_toward(Vector2.ZERO, 1400 * delta)
	velocity = knockback_velocity
	move_and_slide()

func take_damage(damage_dealt:int, knockback:float, attacker:Node2D):
	if state == states.dead: return
	health -= damage_dealt
	apply_knockback(knockback*0.6, attacker)
	animator.play("damage")
	var init = $ColorRect.position
	for i in range(10):
		$ColorRect.position = get_shake_pos(6, init)
		await get_tree().process_frame
	$ColorRect.position = init

func apply_knockback(force:float, attacker:Node2D):
	velocity = Vector2.ZERO
	var direction = global_position.direction_to(attacker.global_position)
	knockback_velocity = -direction*force

func get_shake_pos(magnitude, initial_position) -> Vector2:
	var random_offset = Vector2(randf_range(-magnitude, magnitude), randf_range(-magnitude, magnitude))
	return initial_position + random_offset
