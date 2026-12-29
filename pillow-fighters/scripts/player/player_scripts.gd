extends CharacterBody2D

@onready var damage_indicator = preload("res://scenes/ui/damage_indicator.tscn")
@onready var game_menu: Control = $"../CanvasLayer/GameMenu"
@onready var multiplayer_spawner: MultiplayerSpawner = $"../MultiplayerSpawner"

@onready var arm_axis = $ArmAxis
@onready var hitbox = $ArmAxis/Hitbox
@onready var body: Sprite2D = $Body
@onready var animator: AnimationPlayer = $Animator
@onready var invincibility_timer: Timer = $InvincibilityTimer
@onready var stun_timer: Timer = $StunTimer
@onready var load_time: Timer = $LoadTime
@onready var ability_cooldown: Timer = $AbilityCooldown

@onready var color_rect: ColorRect = $ArmAxis/AnimAxis/ColorRect
@onready var outline: ColorRect = $ArmAxis/AnimAxis/Outline
@onready var hitbox_shape: CollisionShape2D = $ArmAxis/Hitbox/CollisionShape2D

@export var class_id:StringName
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

func set_class_params():
	if class_id == &"": return
	type = ClassRegistry.get_class_resource(class_id)
	#print(type)
	if not color_rect or not hitbox_shape or not outline: return
	hitbox_shape.position = Vector2((type.PILLOW_LENGTH-color_rect.size.x)/2,0)
	color_rect.size = Vector2(type.PILLOW_LENGTH, type.PILLOW_THICKNESS)
	outline.size = Vector2(type.PILLOW_LENGTH+6, type.PILLOW_THICKNESS+6)
	hitbox_shape.shape = hitbox_shape.shape.duplicate()
	hitbox_shape.shape.size = Vector2(type.PILLOW_LENGTH, type.PILLOW_THICKNESS) + Vector2(41, 16)

func _ready() -> void:
	current_rotation = arm_axis.rotation
	last_rotation = arm_axis.rotation
	
	set_class_params()
	
	if is_multiplayer_authority():
		game_menu.update_health(health,max_health)
		game_menu.set_up_ability(type)
		print("Client #" + name + " Initialized.")
		#print(type, " and ", class_id)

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
				contact.take_damage(floor(5*swing_velocity*10*type.DAMAGE_MULTIPLIER), 450.0*swing_velocity*4*type.KNOCKBACK_MULTIPLIER, name.to_int())
				hitbox_contacts.erase(contact)
	last_rotation = current_rotation
	
	if Input.is_action_pressed("playerAbility"):
		fire_ability()
	
	movement(delta)
	move_and_slide()

func movement(delta:float):
	var input_dir = Input.get_vector("moveLeft", "moveRight", "moveUp", "moveDown")
	var target_velocity = (type.SPEED*400) * delta * input_dir
	if state != states.idle or health == 0:
		knockback_velocity = knockback_velocity.move_toward(Vector2.ZERO, (type.SPEED*50)*delta)
		velocity = knockback_velocity
		return
	velocity = velocity.move_toward(target_velocity, (type.SPEED*50)*delta)

func take_damage(damage_dealt:int, knockback:float, attacker_peer_id:int):
	server_damage.rpc_id(1, damage_dealt, knockback, attacker_peer_id)

@rpc("any_peer", "call_local", "reliable")
func server_damage(damage_dealt:int, knockback:float, attacker_peer_id:int):
	if not multiplayer.is_server(): return
	if health == 0 or not invincibility_timer.is_stopped(): return
	
	health = max(0, health-damage_dealt)
	invincibility_timer.start()
	if health <= 0:
		state = states.dead
		collision_layer = 0
		collision_mask = 0
		die()
	else:
		state = states.stunned
	#print(state, ", Health: ", health)
	
	var verified_attacker_id := multiplayer.get_remote_sender_id()
	client_damage.rpc(health, damage_dealt, knockback, verified_attacker_id)

@rpc("any_peer", "call_local", "reliable")
func client_damage(new_health:int, damage_dealt:int, knockback:float, attacker_peer_id:int) -> void:
	if multiplayer.get_remote_sender_id() != 1: return
	
	health = new_health
	stun_timer.start()
	
	var ind = damage_indicator.instantiate()
	ind.get_child(0).text = str(damage_dealt)
	ind.global_position = global_position
	get_tree().current_scene.add_child(ind)
	
	var attacker = get_tree().current_scene.get_node_or_null(str(attacker_peer_id))
	if attacker:
		apply_knockback(knockback, attacker)
	
	if health <= 0:
		animator.play("death")
		state = states.dead
	else:
		animator.play("damage")
		state = states.stunned
	
	var init = body.position
	for i in range(10):
		body.position = GameFunctions.get_shake_pos(6, init)
		await get_tree().process_frame
	body.position = init

func die():
	if not multiplayer.is_server(): return
	await get_tree().create_timer(3).timeout
	var peer_id := name.to_int()
	multiplayer_spawner.despawn_player(peer_id)

func fire_ability():
	server_fire_ability.rpc_id(1)

@rpc("any_peer", "call_local", "reliable")
func server_fire_ability():
	if not multiplayer.is_server(): return
	if not ability_cooldown.is_stopped(): return
	type.main_ability(self)
	ability_cooldown.wait_time = type.ABILITY_COOLDOWN
	ability_cooldown.start()

@rpc("any_peer", "call_local", "reliable")
func client_fire_ability(args:Dictionary):
	if multiplayer.get_remote_sender_id() != 1: return
	type.client_fire(self, args)
	if is_multiplayer_authority():
		game_menu.on_ability_fired()

func _exit_tree() -> void:
	# Only show the UI on the specific client whose player just died
	if is_multiplayer_authority():
		game_menu.class_select()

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
