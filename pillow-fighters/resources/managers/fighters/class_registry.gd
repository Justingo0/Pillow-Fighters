extends Node

const CLASSES: Dictionary = {
	&"basic": preload("res://resources/data/fighters/basic.tres"),
	&"tank": preload("res://resources/data/fighters/tank.tres"),
	&"fluff": preload("res://resources/data/fighters/fluff.tres"),
}

func get_class_resource(class_id: StringName) -> Resource:
	return CLASSES.get(class_id, CLASSES[&"basic"])
