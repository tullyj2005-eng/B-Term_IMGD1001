extends Area2D

@export var health := 20


func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("Player_Attack"):
		print("hit")
		health -= 5
	
	if health <= 0:
		get_parent().queue_free()
