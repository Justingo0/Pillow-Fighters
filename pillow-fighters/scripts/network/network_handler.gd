extends Node

const IP_ADDRESS:String = "localhost"
var PORT:int = 420

var peer: ENetMultiplayerPeer

func start_server() -> void:
	peer = ENetMultiplayerPeer.new()
	peer.create_server(PORT)
	multiplayer.multiplayer_peer = peer
	
	get_tree().current_scene.get_node("MultiplayerSpawner").spawn_server_player()
	#await get_tree().create_timer(0.2).timeout
	#get_tree().current_scene.get_node("MultiplayerSpawner").spawned.emit(get_tree().current_scene.get_node("1"))

func start_client() -> void:
	peer = ENetMultiplayerPeer.new()
	peer.create_client(IP_ADDRESS, PORT)
	multiplayer.multiplayer_peer = peer
