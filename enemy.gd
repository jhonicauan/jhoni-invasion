extends CharacterBody3D

var hits = 0
var hashited = false
var can_shoot = true
var can_move = true
var player = null
signal morreu
@export var speed = 1.5
@onready var sprite = $JhoniSprites
@onready var nav_agent = $NavigationAgent3D
@onready var shoot_distance = $RayCast3D
func _ready() -> void:
	nav_agent.path_desired_distance = 0.5
	nav_agent.target_desired_distance = 1.0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if player == null:
		velocity = velocity.move_toward(Vector3.ZERO,speed)
		move_and_slide()
		return
	elif player.alive and hits != 3 and player != null: 
		var player_distance = player.global_position - global_position
		if can_shoot:
			shoot_distance.target_position = to_local(player.global_position)
			shoot_distance.force_raycast_update()
			
			var can_see = false
			
			if shoot_distance.is_colliding():
				var target = shoot_distance.get_collider()
				if target == player:
					can_see = true
			
			if can_see and abs(player_distance.z) <= 1.5:
				can_shoot = false
				can_move = false
				sprite.play("shoot")
				$SomTiroMal.play()
				player.damage()
				await get_tree().create_timer(1.0).timeout
				can_move = true
				$ShootDelay.start()
		nav_agent.target_position = player.global_position
		if can_move and hits != 3:
			if nav_agent.is_navigation_finished():
				velocity = velocity.move_toward(Vector3.ZERO, speed)
				move_and_slide()
				sprite.play("idle")
				return
			var next_position = nav_agent.get_next_path_position()
			var direction = (next_position - global_position).normalized()
			
			velocity.x = direction.x * speed
			velocity.z = direction.z * speed
			sprite.play("walk")
			move_and_slide()
	else:
		velocity = velocity.move_toward(Vector3.ZERO,speed)
		move_and_slide()
		return

func hit_damage():
	hits += 1
	can_move = false
	can_shoot = false
	var animation = "hit"+str(hits)
	
	sprite.play(animation)
	await get_tree().create_timer(1.0).timeout
	if hits == 3:
		morreu.emit()
		queue_free()
	else:
		sprite.play("idle")
		if $ShootDelay.is_stopped():
			can_shoot = true
		can_move = true


func _on_detection_area_body_entered(body: Node3D) -> void:
	if body.name == "Player":
		player = body
		$Discurso.play()


func _on_shoot_delay_timeout() -> void:
	can_shoot = true
