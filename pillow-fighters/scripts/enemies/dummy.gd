extends CharacterBody2D

@onready var animator = $Animator
@onready var invincibility_timer: Timer = $InvincibilityTimer
@onready var color_rect: Sprite2D = $Body
@onready var damage_indicator = preload("uid://cl4rrowfxo4ni")

var health = 99999

var knockback_velocity: Vector2 = Vector2.ZERO

enum states {idle, dead}
@export var state = states.idle

func _ready() -> void:
	NetworkHandler.on_disconnect.connect(func():
		global_position = Vector2.ZERO)

func _physics_process(delta: float) -> void:
	knockback_velocity = knockback_velocity.move_toward(Vector2.ZERO, 1400 * delta)
	velocity = knockback_velocity
	move_and_slide()

func take_damage(damage_dealt:int, knockback:float, attacker_peer_id:int) -> void:
	server_damage.rpc_id(1, damage_dealt, knockback, attacker_peer_id)

@rpc("any_peer", "call_local", "reliable")
func server_damage(damage_dealt:int, knockback:float, attacker_peer_id:int) -> void:
	if not multiplayer.is_server(): return
	if state == states.dead or not invincibility_timer.is_stopped(): return
	health -= damage_dealt
	var attacker = get_tree().current_scene.get_node(str(attacker_peer_id))
	apply_knockback(knockback, attacker)
	invincibility_timer.start()
	
	client_damage.rpc(health, damage_dealt)

@rpc("authority", "call_local", "reliable")
func client_damage(new_health:int, damage_dealth:int) -> void:
	animator.play("damage")
	var init = color_rect.position
	for i in range(10):
		color_rect.position = GameFunctions.get_shake_pos(6, init)
		await get_tree().process_frame
	color_rect.position = init
	var ind = damage_indicator.instantiate()
	ind.get_child(0).text = str(damage_dealth)
	ind.global_position = global_position
	get_tree().current_scene.add_child(ind)
	health = new_health

func apply_knockback(force:float, attacker:Node2D) -> void:
	velocity = Vector2.ZERO
	var direction = global_position.direction_to(attacker.global_position)
	knockback_velocity = -direction*force
