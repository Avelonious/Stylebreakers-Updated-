class_name Hurtbox
extends Area2D

func _on_area_entered(area: Area2D) -> void:
	print("Hurtbox on ", owner.name, " hit by: ", area.name)
	var attacker = area.owner
	if area.has_method("get_damage"):
		print("Damage: ", area.get_damage())
		owner.take_damage(area.get_damage())
	
	if attacker != null and attacker.has_method("charge_meter"):
			attacker.charge_meter(10)
