extends Label

var count = 5
@onready var enemy_counter: Label = $"."

func lower_count():
	count -= 1
	enemy_counter.text = "Enemies Left: " + str(count)
