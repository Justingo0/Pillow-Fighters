extends Button

@export var tween_speed:float
@export var tween_scale:Vector2 = Vector2(1,1)
@export var tween_scale_indent:Vector2 = Vector2(1,1)

var tween_transistion = Tween.TRANS_QUAD

func _ready() -> void:
	mouse_entered.connect(_mouse_entered)
	mouse_exited.connect(_reset)
	button_down.connect(_button_down)
	button_up.connect(_reset)

func _mouse_entered():
	if disabled: return
	var tween = create_tween()
	tween.tween_property(self, "offset_transform_scale", tween_scale, tween_speed).set_trans(tween_transistion)
	tween.play()

func _reset():
	if disabled: return
	var tween = create_tween()
	tween.tween_property(self, "offset_transform_scale", Vector2(1,1), tween_speed).set_trans(tween_transistion)
	tween.play()

func _button_down():
	if disabled: return
	var tween = create_tween()
	tween.tween_property(self, "offset_transform_scale", tween_scale_indent, tween_speed).set_trans(tween_transistion)
	tween.play()
