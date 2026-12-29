extends Control

@onready var health_bar: ProgressBar = $HealthBar
@onready var percentage: Label = $HealthBar/Percentage
@onready var camera: Camera2D = $"../../Camera"
@onready var grayscale: ColorRect = $Grayscale
@onready var code_button: Button = $Code
@onready var class_selection: HBoxContainer = $ClassSelector/ClassSelection
@onready var class_selector: Control = $ClassSelector

@onready var ability_button: TextureRect = $AbilityButton/Icon
@onready var fill: Panel = $AbilityButton/Icon/Fill
@onready var time: Label = $AbilityButton/Time
@onready var ability_timer: Timer = $AbilityButton/AbilityTimer

var ability_resource:FighterStats

func _ready() -> void:
	NetworkHandler.on_connection_success.connect(on_connected)
	NetworkHandler.on_disconnect.connect(on_disconnect)
	health_bar.hide()

func on_connected():
	show()

func on_disconnect():
	hide()

func _physics_process(_delta: float) -> void:
	if not ability_timer.is_stopped():
		fill.scale.y = ability_timer.time_left/ability_resource.ABILITY_COOLDOWN
		time.text = str(floor(ability_timer.time_left*10)/10)
	else:
		fill.hide()
		time.hide()

func update_health(health:int,max_health:int):
	health_bar.value = health
	health_bar.max_value = max_health
	if health > 0.0:
		health_bar.show()
		var mat = grayscale.material as ShaderMaterial
		mat.set_shader_parameter("saturation", 1.0)
		camera.zoom = Vector2(1,1)
	else:
		on_dead()
	percentage.text = str(health)+"/"+str(max_health)
	if health == max_health: return
	var init = camera.offset
	for i in range(10):
		camera.offset = GameFunctions.get_shake_pos(3, init)
		await get_tree().process_frame
	camera.offset = init

func set_up_ability(class_resource:FighterStats):
	ability_timer.wait_time = class_resource.ABILITY_COOLDOWN
	ability_button.texture = class_resource.ABILITY_ICON
	ability_resource = class_resource

func on_ability_fired():
	ability_timer.start()
	fill.show()
	time.show()

func on_dead():
	var tween = create_tween()
	tween.tween_property(grayscale.material, "shader_parameter/saturation", 0.0, 0.2)
	tween.tween_property(camera, "zoom", Vector2(0.7,0.7), 0.2)
	tween.play()

func class_select():
	health_bar.visible = false
	class_selection.set_class_tiles()
	class_selector.visible = true
	var tween = create_tween()
	tween.tween_property(grayscale.material, "shader_parameter/saturation", 1.0, 0.2)
	tween.tween_property(camera, "zoom", Vector2(1,1), 0.2)
	tween.play()

func _on_leave_pressed() -> void:
	if multiplayer.multiplayer_peer:
		NetworkHandler.disconnect_client()
	if multiplayer.is_server():
		NetworkHandler.disconnect_host()

func _on_code_pressed() -> void:
	DisplayServer.clipboard_set(code_button.text)
