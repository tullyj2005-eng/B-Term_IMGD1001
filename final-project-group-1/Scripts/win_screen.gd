extends Control

func _restart() -> void:
	get_tree().change_scene_to_file("res://Scenes/Levels/level_1.tscn")

func _menu() -> void:
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

func _quit() -> void:
	get_tree().quit()
