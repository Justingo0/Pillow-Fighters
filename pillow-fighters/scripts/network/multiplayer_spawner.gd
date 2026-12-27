extends MultiplayerSpawner

@onready var camera: Camera2D = $"../Camera"
@onready var spawns = $"../Map/Spawns".get_children()

@onready var player_char = preload("res://scenes/player/player_character.tscn")

func _ready() -> void:
	#multiplayer.peer_connected.connect(func(id:int):
		#spawn_player(id))
	multiplayer.peer_disconnected.connect(despawn_player)
	spawned.connect(on_spawned)
	despawned.connect(despawn_player_node)
	
	spawn_function = _spawn_player_custom

func spawn_player(id:int, class_id:StringName="") -> void:
	if not multiplayer.is_server(): return
	
	var player:Node = player_char.instantiate()
	player.name = str(id)
	player.class_id = class_id
	
	get_node(spawn_path).call_deferred("add_child", player)
	await get_tree().create_timer(0.05).timeout
	player.set_spawn_position.rpc_id(player.get_multiplayer_authority(), spawns.pick_random().global_position)
	spawned.emit(player)

func on_class_selected(class_id: StringName) -> void:
	request_respawn.rpc_id(1, class_id)

@rpc("any_peer", "call_local", "reliable")
func request_respawn(class_id:StringName="") -> void:
	if not multiplayer.is_server():
		return
	var peer_id: int = multiplayer.get_remote_sender_id()
	#var existing := get_tree().current_scene.get_node_or_null(str(peer_id))
	#if existing:
		#existing.queue_free()
	#print(peer_id)
	if multiplayer.get_peers().has(peer_id) or peer_id == 1:
		#spawn_player(peer_id, class_id)
		var new_player = spawn({
			"peer_id": peer_id,
			"class_id": class_id
		})
		if peer_id == 1:
			spawned.emit(new_player)
		new_player.set_spawn_position.rpc_id(new_player.get_multiplayer_authority(), spawns.pick_random().global_position)

func _spawn_player_custom(data: Dictionary) -> Node:
	var player = player_char.instantiate()
	player.name = str(data["peer_id"])
	player.class_id = data["class_id"] # Set BEFORE entering the tree
	return player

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
