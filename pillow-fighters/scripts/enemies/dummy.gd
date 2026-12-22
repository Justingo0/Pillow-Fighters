extends CharacterBody2D

var health = 99999

func take_damage(damage_dealt:int, _knockback:float):
	health -= damage_dealt
	print("OUCHIE")
