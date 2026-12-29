extends Resource
class_name FighterStats

@export var NAME:String
@export_multiline() var DESCRIPTION:String
@export var ICON:Texture2D
@export_enum("Melee", "Tank", "Range", "Demolition") var MAIN_CLASS:String = "Melee"
@export_enum("Support", "Assassin", "Initiator") var SECONDARY_CLASS:String = "Melee"

@export_category("Combat Settings")
@export_range(1,150,1) var SPEED:float
@export_range(1,5,0.1) var DAMAGE_MULTIPLIER:float = 1.0
@export_range(1,5,0.1) var KNOCKBACK_MULTIPLIER:float = 1.0

@export_category("Pillow Settings")
@export var SWING_VELOCITY:float = 0.1 ## Velocity required for an attack to occur.
@export_range(10,150,1) var PILLOW_LENGTH:float = 42.0
@export_range(10,60,1) var PILLOW_THICKNESS:float = 20.0

@export_category("Ability Settings")
@export var ABILITY_ICON:Texture2D
@export var RECALLABLE:bool = false
@export_range(0.5,60,0.5) var ABILITY_COOLDOWN:float = 0.1 ## In seconds. duh

func main_ability(_player:CharacterBody2D) -> void:
	pass

func client_fire(_player:CharacterBody2D, _args:Dictionary) -> void:
	pass

func recall_ability(_player:CharacterBody2D):
	pass
