extends Control

@onready var health_bar: ProgressBar = $HealthBar
@onready var camera: Camera2D = $"../../Camera"

func _ready() -> void:
	NetworkHandler.on_connection_success.connect(on_connected)
	NetworkHandler.on_disconnect.connect(on_disconnect)

func on_connected():
	visible = true

func on_disconnect():
	visible = false

func update_health(health:int,max_health:int):
	health_bar.value = health
	health_bar.max_value = max_health
	if health == max_health: return
	var init = camera.offset
	for i in range(10):
		camera.offset = GameFunctions.get_shake_pos(3, init)
		await get_tree().process_frame
	camera.offset = init

func _on_leave_pressed() -> void:
	if multiplayer.multiplayer_peer:
		NetworkHandler.disconnect_client()
	if multiplayer.is_server():
		NetworkHandler.disconnect_host()
