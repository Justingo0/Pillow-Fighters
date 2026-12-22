extends CharacterBody2D

@onready var arm_axis = $ArmAxis
@onready var hitbox = $ArmAxis/Hitbox

@onready var attack_cooldown = $AttackCooldown

@onready var animator = $Animator

@export var type:FighterStats

enum states {idle, attack, dead}
var state = states.idle

func _physics_process(delta: float) -> void:
	arm_axis.look_at(get_global_mouse_position())
	
	if Input.is_action_pressed("attack"):
		attack()
	
	movement(delta)
	move_and_slide()

func movement(delta:float):
	var input_dir = Input.get_vector("moveLeft", "moveRight", "moveUp", "moveDown")
	var target_velocity = (type.SPEED*400) * delta * input_dir * (0.25 if state == states.attack else 1.0)
	velocity = velocity.move_toward(target_velocity, type.SPEED)

func attack():
	if not attack_cooldown.is_stopped(): return
	state = states.attack
	attack_cooldown.start()
	
	var attackers = hitbox.get_overlapping_bodies()
	var hit = false
	for attacker in attackers:
		if attacker == self: continue
		if "take_damage" in attacker:
			attacker.take_damage(5, 0)
			hit = true
	
	if animator.current_animation == "attack_2" or animator.current_animation == "start_attack":
		animator.play('attack')
	elif animator.current_animation == "attack":
		animator.play('attack_2')
	else:
		animator.play('start_attack')
	velocity = Vector2.from_angle(arm_axis.global_rotation) * 600

func _on_attack_cooldown_timeout() -> void:
	state = states.idle
