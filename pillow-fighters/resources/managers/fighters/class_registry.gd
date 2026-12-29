extends Node

const CLASSES: Dictionary = {
	&"basic": preload("res://resources/data/fighters/basic/basic.tres"),
	&"fluff": preload("res://resources/data/fighters/fluff/fluff.tres"),
	&"tank": preload("res://resources/data/fighters/tank/tank.tres"),
}

func get_class_resource(class_id: StringName) -> Resource:
	return CLASSES.get(class_id, CLASSES[&"basic"])
