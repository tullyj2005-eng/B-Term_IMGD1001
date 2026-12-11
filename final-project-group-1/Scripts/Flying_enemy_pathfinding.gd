extends CharacterBody2D

@export var speed := 100.0
@export var sight_range := 600.0
@export var attack_range := 35.0
@export var ray_overshoot := 64.0   # how far past the player the ray reaches
@export var bounce_time := 0.3      # how long the bat flies back after hitting the player
@export var dash = 300
@export var damage := 10

@onready var raycast: RayCast2D = $RayCast2D
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var target: Node2D = null      #
var is_attacking := false
var bounce_timer := 0.0
var spent := false


func _ready() -> void:
	raycast.enabled = true
	raycast.hit_from_inside = true
	raycast.add_exception(self)


func _physics_process(delta: float) -> void:
	if spent:   # NEW: already used its one hit, do nothing
		return

	# Bouncing back after hitting the player: keep the bounce velocity until the timer runs out
	if bounce_timer > 0.0:
		bounce_timer -= delta
		move_and_slide()
		if bounce_timer <= 0.0:   # NEW: bounce finished, the kamikaze bat is done
			disappear()
		return
	
	

	var player := get_visible_player()

	# Up/down: fly toward the player's height (slows near it so it doesn't jitter)
	if player:
		var dy := get_aim_point(player).y - global_position.y
		velocity.y = clampf(dy * 5.0, -speed, speed)
	else:
		velocity.y = move_toward(velocity.y, 0.0, speed)

	var dx := 0.0
	if player:
		dx = player.global_position.x - global_position.x
		sprite.flip_h = dx < 0.0   # face the player
		velocity.x = signf(dx) * speed
		if global_position.distance_to(get_aim_point(player)) <= attack_range:   # close on both axes, not just left/right
			attack_player(player, dx)
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed)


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

	return target   # objects in the way no longer stop it from chasing


# Center of the player's collision shape, withou this the raycast points at his feet
func get_aim_point(body: Node2D) -> Vector2:
	for child in body.get_children():
		if child is CollisionShape2D and child.shape:
			return child.global_position
	return body.global_position


func attack_player(player, dx) -> void:
	sprite.flip_h = dx < 0.0   # face the player
	velocity.x = signf(dx) * dash
	if hit_player(player):   # it hit the player: bounce off
		velocity.x = signf(dx) * -dash
		bounce_timer = bounce_time
		player.damaged(damage)   # hurt the player once, only when it actually hits


# True if the bat bumped into the player on its last move
func hit_player(player) -> bool:
	for i in get_slide_collision_count():
		if get_slide_collision(i).get_collider() == player:
			return true
	return false
	
func disappear() -> void:
	spent = true
	visible = false
	velocity = Vector2.ZERO
	$CollisionShape2D.set_deferred("disabled", true)   
	$Area2D.set_deferred("monitoring", false) 



func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		target = body


func _on_area_2d_body_exited(_body: Node2D) -> void:
	if _body == target:
		target = null
