extends MultiplayerSpawner

@onready var camera: Camera2D = $"../Camera"
@onready var spawns = $"../Map/Spawns".get_children()

@onready var player_char = preload("res://scenes/player/player_character.tscn")

func _ready() -> void:
	multiplayer.peer_connected.connect(spawn_player)
	multiplayer.peer_disconnected.connect(despawn_player)
	spawned.connect(on_spawned)
	despawned.connect(despawn_player_node)

func spawn_player(id:int) -> void:
	if not multiplayer.is_server(): return
	
	var player:Node = player_char.instantiate()
	player.name = str(id)
	
	get_node(spawn_path).call_deferred("add_child", player)
	await get_tree().create_timer(0.05).timeout
	player.set_spawn_position.rpc_id(player.get_multiplayer_authority(), spawns.pick_random().global_position)

func spawn_server_player() -> void:
	if not multiplayer.is_server(): return
	
	var player:Node = player_char.instantiate()
	player.name = "1"
	
	get_node(spawn_path).call_deferred("add_child", player)
	player.global_position = spawns.pick_random().global_position
	camera.target = player

func despawn_player(id:int) -> void:
	if not multiplayer.is_server(): return
	
	var player:Node2D = get_tree().current_scene.get_node_or_null(str(id))
	if player:
		player.call_deferred("queue_free")

func despawn_player_node(player:Node2D) -> void:
	if not multiplayer.is_server(): return
	if player:
		player.call_deferred("queue_free")


func on_spawned(node:Node2D):
	if node.is_multiplayer_authority():
		camera.target = node
