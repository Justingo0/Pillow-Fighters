extends MultiplayerSpawner

@onready var camera: Camera2D = $"../Camera"

@onready var player_char = preload("res://scenes/player/player_character.tscn")

func _ready() -> void:
	multiplayer.peer_connected.connect(spawn_player)
	spawned.connect(on_spawned)

func spawn_player(id:int) -> void:
	if not multiplayer.is_server(): return
	
	var player:Node = player_char.instantiate()
	player.name = str(id)
	
	get_node(spawn_path).call_deferred("add_child", player)

func spawn_server_player() -> void:
	if not multiplayer.is_server(): return
	
	var player:Node = player_char.instantiate()
	player.name = "1"
	
	get_node(spawn_path).call_deferred("add_child", player)
	camera.target = player

func on_spawned(node:Node2D):
	if node.is_multiplayer_authority():
		camera.target = node
