extends Control

@onready var line_edit: LineEdit = $Actions/Join/LineEdit
@onready var join: Button = $Actions/Join

func _ready() -> void:
	NetworkHandler.on_connection_failed.connect(on_connection_failed)
	NetworkHandler.on_connection_success.connect(on_connected)
	NetworkHandler.on_disconnect.connect(on_disconnect)

func _on_server_pressed() -> void:
	NetworkHandler.start_server()

func _on_client_pressed() -> void:
	line_edit.text = ""
	line_edit.visible = true
	line_edit.grab_focus()
	join.text = ""

func _on_line_edit_text_submitted(new_text: String) -> void:
	if new_text:
		NetworkHandler.start_client(new_text)

func on_connected():
	visible = false

func on_disconnect():
	visible = true
	line_edit.visible = false
	line_edit.text = ""
	join.text = "Join Server"

func on_connection_failed():
	print("Connection Failed.")

#func _on_leave_pressed() -> void:
	#if multiplayer.multiplayer_peer:
		#NetworkHandler.disconnect_client()
	#if multiplayer.is_server():
		#NetworkHandler.disconnect_host()

func _on_line_edit_editing_toggled(toggled_on: bool) -> void:
	if not toggled_on:
		line_edit.visible = false
		line_edit.text = ""
		join.text = "Join Server"
