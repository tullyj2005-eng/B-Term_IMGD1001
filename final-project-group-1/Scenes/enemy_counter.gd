extends Label

var count = 5
@onready var enemy_counter: Label = $"."

func lower_count():
	count -= 1
	enemy_counter.text = "Enemies Left: " + str(count)
	if count <= 0:
		get_tree().change_scene_to_file("res://Scenes/win_screen.tscn")
