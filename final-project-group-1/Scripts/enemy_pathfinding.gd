extends CharacterBody2D

@export var speed := 100.0
@export var sight_range := 600.0
@export var attack_range := 35.0
@export var ray_overshoot := 64.0   # how far past the player the ray reaches

@onready var raycast: RayCast2D = $RayCast2D
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var target: Node2D = null      #
var is_attacking := false


func _ready() -> void:
	raycast.enabled = true
	raycast.hit_from_inside = true
	raycast.add_exception(self)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	var player := get_visible_player()

	if is_attacking:
		velocity.x = 0.0
	elif player:
		var dx := player.global_position.x - global_position.x
		sprite.flip_h = dx < 0.0   # face the player
		if absf(dx) <= attack_range:
			attack_player()
		else:
			velocity.x = signf(dx) * speed
			sprite.play("Running")
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed)
		sprite.play("Idle")

	move_and_slide()   



func get_visible_player() -> Node2D:
	if target == null:
		return null

	var to_target := get_aim_point(target) - raycast.global_position
	if to_target.length() > sight_range:
		return null


	var aim_point := raycast.global_position + to_target.normalized() * (to_target.length() + ray_overshoot)
	raycast.target_position = raycast.to_local(aim_point)
	raycast.force_raycast_update()

	if raycast.is_colliding() and raycast.get_collider() == target:
		return target
	return null


# Center of the player's collision shape, withou this the raycast points at his feet
func get_aim_point(body: Node2D) -> Vector2:
	var shape := body.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape:
		return shape.global_position
	return body.global_position   


func attack_player() -> void:
	is_attacking = true
	velocity.x = 0.0
	sprite.play("Attack")
	await sprite.animation_finished  
	is_attacking = false



func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		target = body


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body == target:
		target = null
