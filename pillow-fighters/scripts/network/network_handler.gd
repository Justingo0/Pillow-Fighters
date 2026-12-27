extends Node

signal on_connection_failed
signal on_connection_success
signal on_disconnect

const IP_ADDRESS:String = "localhost"
var PORT:int = 420

var peer: ENetMultiplayerPeer

func _ready() -> void:
	multiplayer.server_disconnected.connect(disconnect_client)
	
	on_disconnect.connect(func():
		for player in get_tree().current_scene.get_children():
			if player is CharacterBody2D and player.is_in_group("Player"):
				player.queue_free())

func start_server() -> void:
	peer = ENetMultiplayerPeer.new()
	peer.create_server(PORT)
	multiplayer.multiplayer_peer = peer
	on_connection_success.emit()
	
	#get_tree().current_scene.get_node("MultiplayerSpawner").spawn_server_player()
	#await get_tree().create_timer(0.2).timeout
	#get_tree().current_scene.get_node("MultiplayerSpawner").spawned.emit(get_tree().current_scene.get_node("1"))

func start_client(ip:String) -> void:
	peer = ENetMultiplayerPeer.new()
	var error = peer.create_client(ip, PORT)
	if error != OK:
		print("Invalid IP format or failed to initialize client.")
		return
	multiplayer.multiplayer_peer = peer
	multiplayer.connected_to_server.connect(func(): on_connection_success.emit())
	multiplayer.connection_failed.connect(func(): on_connection_failed.emit())
	#on_connection_success.emit()

func disconnect_client() -> void:
	if multiplayer.multiplayer_peer:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
		on_disconnect.emit()

func disconnect_host() -> void:
	if multiplayer.is_server():
		notify_server_closing.rpc()
		await get_tree().create_timer(0.1).timeout
		disconnect_client()

@rpc("authority", "call_remote", "reliable")
func notify_server_closing() -> void:
	disconnect_client()
