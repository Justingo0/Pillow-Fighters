extends CharacterBody2D

@onready var arm_axis = $ArmAxis
@onready var hitbox = $ArmAxis/Hitbox

@export var type:FighterStats

enum states {idle, attack, dead}
var state = states.idle

@export var swing_velocity:float

var last_rotation := 0.0
var current_rotation := 0.0

var hitbox_contacts := []
var mouse_pos

func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())

func _ready() -> void:
	current_rotation = arm_axis.rotation
	last_rotation = arm_axis.rotation

func _physics_process(delta: float) -> void:
	if not is_multiplayer_authority(): return
	if get_window().has_focus():
		mouse_pos = get_local_mouse_position()
	current_rotation = lerp_angle(current_rotation, Vector2.ZERO.angle_to_point(mouse_pos), 10*delta)
	arm_axis.rotation = current_rotation
	swing_velocity = abs(arm_axis.rotation - last_rotation)
	if swing_velocity > type.SWING_VELOCITY:
		#print(swing_velocity)
		for contact in hitbox_contacts:
			if contact and contact is CharacterBody2D and contact.has_method("take_damage"):
				contact.take_damage(5, 550.0, name.to_int())
				hitbox_contacts.erase(contact)
	#if swing_velocity > 0.25:
		#print(swing_velocity)
	#print(arm_axis.rotation_degrees)
	last_rotation = current_rotation
	
	movement(delta)
	move_and_slide()

func movement(delta:float):
	var input_dir = Input.get_vector("moveLeft", "moveRight", "moveUp", "moveDown")
	var target_velocity = (type.SPEED*400) * delta * input_dir * (0.25 if state == states.attack else 1.0)
	velocity = velocity.move_toward(target_velocity, type.SPEED)

#func attack():
	#if not attack_cooldown.is_stopped(): return
	#state = states.attack
	#attack_cooldown.start()
	#
	#var attackers = hitbox.get_overlapping_bodies()
	#var hit = false
	#for attacker in attackers:
		#if attacker == self: continue
		#if "take_damage" in attacker:
			#attacker.take_damage(5, 450.0, self)
			#hit = true
	#
	#attacking = true
	#
	#if animator.current_animation == "attack_2" or animator.current_animation == "start_attack":
		#animator.play('attack')
	#elif animator.current_animation == "attack":
		#animator.play('attack_2')
	#else:
		#animator.play('start_attack')
	#velocity = Vector2.from_angle(arm_axis.global_rotation) * 500

func _on_attack_cooldown_timeout() -> void:
	state = states.idle

func _on_hitbox_body_entered(body: Node2D) -> void:
	if swing_velocity < type.SWING_VELOCITY: return
	if body is CharacterBody2D:
		if not body in hitbox_contacts:
			hitbox_contacts.append(body)
		#if "take_damage" in body:
			#body.take_damage(5, 550.0, self)

func _on_bounding_area_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		if body in hitbox_contacts:
			hitbox_contacts.erase(body)
