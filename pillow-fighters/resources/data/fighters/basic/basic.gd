extends FighterStats

@export var DASH_HITBOX:Shape2D

func main_ability(player:CharacterBody2D):
	var arm_axis = player.get_node_or_null("ArmAxis")
	if arm_axis:
		var direction = Vector2.from_angle(arm_axis.global_rotation)
		player.client_fire_ability.rpc({"direction":direction})
		
		var hitbox = arm_axis.get_node_or_null("Hitbox").duplicate() as Area2D
		if hitbox:
			print("Attack Start")
			for callable in hitbox.body_entered.get_connections():
				hitbox.body_entered.disconnect(callable["callable"])
			arm_axis.add_child(hitbox)
			hitbox.body_entered.connect(func(node:Node2D):
				print(node)
				if node.has_method("take_damage") and node != player:
					node.take_damage(20, 550.0, player.name.to_int()))
					#node.server_damage.rpc_id(node.get_multiplayer_authority(), 20, 550.0, player.name.to_int()))
			
			await player.get_tree().create_timer(0.1).timeout
			hitbox.queue_free()
			print("Attack End")

func client_fire(player:CharacterBody2D, args:Dictionary):
	player.velocity = args["direction"] * 1000
	
	var arm_axis = player.get_node_or_null("ArmAxis")
	if arm_axis:
		var hitbox = arm_axis.get_node_or_null("Hitbox").duplicate() as Area2D
		if hitbox:
			print("Attack Start")
			for callable in hitbox.body_entered.get_connections():
				hitbox.body_entered.disconnect(callable["callable"])
			arm_axis.add_child(hitbox)
			hitbox.body_entered.connect(func(node:Node2D):
				print(node)
				if node.has_method("take_damage") and node != player:
					node.take_damage(20, 550.0, player.name.to_int()))
					#node.server_damage.rpc_id(node.get_multiplayer_authority(), 20, 550.0, player.name.to_int()))
			
			await player.get_tree().create_timer(0.1).timeout
			hitbox.queue_free()
			print("Attack End")

func recall_ability(player:CharacterBody2D):
	# No Recall
	pass
