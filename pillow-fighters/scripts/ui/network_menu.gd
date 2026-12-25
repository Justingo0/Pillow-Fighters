extends Control

@onready var actions: VBoxContainer = $Actions
@onready var action_label: Label = $ActionLabel

func _on_server_pressed() -> void:
	NetworkHandler.start_server()
	actions.visible = false
	action_label.visible = true
	action_label.text = "Server Started"

func _on_client_pressed() -> void:
	NetworkHandler.start_client()
	actions.visible = false
	action_label.visible = true
	action_label.text = "Client Started"
