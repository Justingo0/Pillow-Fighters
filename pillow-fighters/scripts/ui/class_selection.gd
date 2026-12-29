extends HBoxContainer

@onready var multiplayer_spawner: MultiplayerSpawner = $"../../../../MultiplayerSpawner"

var selected_classes = []

func _ready() -> void:
	get_parent().show()
	set_class_tiles()

func set_class_tiles():
	var class_list = ClassRegistry.CLASSES.duplicate().keys()
	selected_classes = []
	for i in range(3):
		var class_resource = class_list.pick_random()
		var class_selector = get_child(i)
		class_selector.get_node("Sorting/Icon/Name").text = ClassRegistry.get_class_resource(class_resource).NAME + "!"
		class_selector.get_node("Sorting/Icon/Description").text = ClassRegistry.get_class_resource(class_resource).DESCRIPTION
		class_list.erase(class_resource)
		selected_classes.append(class_resource)

func _on_class_1_pressed() -> void:
	on_select(0)

func _on_class_2_pressed() -> void:
	on_select(1)

func _on_class_3_pressed() -> void:
	on_select(2)

func on_select(id:int):
	multiplayer_spawner.on_class_selected(selected_classes[id])
	get_parent().hide()
