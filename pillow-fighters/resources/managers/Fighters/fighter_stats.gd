extends Resource
class_name FighterStats

@export var NAME:String
@export_multiline() var DESCRIPTION:String
@export var ICON:Texture2D
@export_enum("Melee", "Tank", "Range", "Demolition") var MAIN_CLASS:String
@export_enum("Support", "Assassin", "Initiator") var SECONDARY_CLASS:String

@export_category("Combat")
@export_range(1,150,1) var SPEED:float
@export_range(1,5,0.1) var DAMAGE_MULTIPLIER:float = 1.0
@export_range(1,5,0.1) var KNOCKBACK_MULTIPLIER:float = 1.0

@export_category("Pillow Settings")
@export var SWING_VELOCITY:float = 0.1 ## Velocity required for an attack to occur.
@export_range(10,150,1) var PILLOW_LENGTH:float = 42.0
@export_range(10,60,1) var PILLOW_THICKNESS:float = 20.0
