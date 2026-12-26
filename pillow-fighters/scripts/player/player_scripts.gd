extends CharacterBody2D

@onready var arm_axis = $ArmAxis
@onready var hitbox = $ArmAxis/Hitbox
@onready var damage_indicator = preload("uid://cl4rrowfxo4ni")
@onready var game_menu: Control = $"../CanvasLayer/GameMenu"
@onready var body: Sprite2D = $Body
@onready var animator: AnimationPlayer = $Animator
@onready var invincibility_timer: Timer = $InvincibilityTimer
@onready var stun_timer: Timer = $StunTimer
@onready var load_time: Timer = $LoadTime

@export var type:FighterStats

enum states {idle, stunned, dead}
var state = states.idle

@export var swing_velocity:float
@export var max_health:int = 100
@export var health:int = 100:
	set(new_val):
		health = new_val
		if is_multiplayer_authority():
			game_menu.update_health(health,max_health)

var last_rotation := 0.0
var current_rotation := 0.0

var hitbox_contacts := []
var mouse_pos := Vector2.ZERO

var knockback_velocity:Vector2

func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())

func _ready() -> void:
	current_rotation = arm_axis.rotation
	last_rotation = arm_axis.rotation
	print("Client #" + name + " Initialized.")
	
	if is_multiplayer_authority():
		game_menu.update_health(health,max_health)

func _physics_process(delta: float) -> void:
	if not is_multiplayer_authority(): return
	if get_window().has_focus():
		mouse_pos = get_local_mouse_position()
	current_rotation = lerp_angle(current_rotation, Vector2.ZERO.angle_to_point(mouse_pos), 10*delta)
	arm_axis.rotation = current_rotation
	swing_velocity = abs(arm_axis.rotation - last_rotation)
	if swing_velocity > type.SWING_VELOCITY and load_time.is_stopped():
		for contact in hitbox_contacts.duplicate():
			if contact and contact is CharacterBody2D and contact.has_method("take_damage"):
				swing_velocity = min(0.3, swing_velocity)
				contact.take_damage(floor(5*swing_velocity*10), 450.0*swing_velocity*4, name.to_int())
				hitbox_contacts.erase(contact)
	last_rotation = current_rotation
	
	movement(delta)
	move_and_slide()

func movement(delta:float):
	var input_dir = Input.get_vector("moveLeft", "moveRight", "moveUp", "moveDown")
	var target_velocity = (type.SPEED*400) * delta * input_dir
	if state == states.stunned:
		knockback_velocity = knockback_velocity.move_toward(Vector2.ZERO, (type.SPEED*50)*delta)
		velocity = knockback_velocity
		return
	velocity = velocity.move_toward(target_velocity, (type.SPEED*50)*delta)

func take_damage(damage_dealt:int, knockback:float, attacker_peer_id:int):
	server_damage.rpc_id(1, damage_dealt, knockback, attacker_peer_id)

@rpc("any_peer", "call_local", "reliable")
func server_damage(damage_dealt:int, knockback:float, attacker_peer_id:int):
	if not multiplayer.is_server(): return
	if state == states.dead or not invincibility_timer.is_stopped(): return
	
	health -= damage_dealt
	invincibility_timer.start()
	
	var verified_attacker_id := multiplayer.get_remote_sender_id()
	client_damage.rpc(health, damage_dealt, knockback, verified_attacker_id)

@rpc("any_peer", "call_local", "reliable")
func client_damage(new_health:int, damage_dealt:int, knockback:float, attacker_peer_id:int) -> void:
	if multiplayer.get_remote_sender_id() != 1: return
	
	var ind = damage_indicator.instantiate()
	ind.get_child(0).text = str(damage_dealt)
	ind.global_position = global_position
	get_tree().current_scene.add_child(ind)
	
	health = new_health
	state = states.stunned
	stun_timer.start()
	
	var attacker = get_tree().current_scene.get_node_or_null(str(attacker_peer_id))
	if attacker:
		apply_knockback(knockback, attacker)
	
	animator.play("damage")
	var init = body.position
	for i in range(10):
		body.position = GameFunctions.get_shake_pos(6, init)
		await get_tree().process_frame
	body.position = init

@rpc("any_peer", "call_local", "reliable")
func set_spawn_position(pos: Vector2) -> void:
	if multiplayer.get_remote_sender_id() != 1:
		return
	global_position = pos

func apply_knockback(force:float, attacker:Node2D) -> void:
	velocity = Vector2.ZERO
	var direction = global_position.direction_to(attacker.global_position)
	knockback_velocity = -direction*force

func _on_hitbox_body_entered(collider: Node2D) -> void:
	if not is_multiplayer_authority(): return
	if collider == self: return
	if collider is CharacterBody2D:
		if not collider in hitbox_contacts:
			hitbox_contacts.append(collider)

func _on_hitbox_body_exited(collider: Node2D) -> void:
	if not is_multiplayer_authority(): return
	if collider is CharacterBody2D:
		if collider in hitbox_contacts:
			hitbox_contacts.erase(collider)

func _on_stun_timer_timeout() -> void:
	state = states.idle
