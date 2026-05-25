extends CharacterBody3D


const SPEED = 5.0
@onready var hand = $PlayerUI/GunBase/Hand
@onready var camera = $Camera3D
@onready var contagem = $PlayerUI/ContagemTiros/Contagem
@onready var contagem2 = $PlayerUI/ContagemVida/Contagem
@onready var shootway = $Camera3D/RayCast3D
@export var sensitivity: float = 0.003

var life = 5
var alive = true

var munition: int = 3
var can_shoot = true

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and alive:
		rotate_y(-event.relative.x * sensitivity)
		camera.rotate_x(-event.relative.y * sensitivity)
		camera.rotation.x = clamp(camera.rotation.x,deg_to_rad(-70),deg_to_rad(70))

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("exit"):
		get_tree().quit()
	if alive:
		var input_dir := Input.get_vector("move_left", "move_right", "move_front", "move_back")
		var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		
		var is_shooting := Input.is_action_just_pressed("shoot")
		
		if Input.is_action_just_pressed("reload") and hand.animation == "idle":
			reload()
		
		if is_shooting and can_shoot:
			shoot()
		
		if direction:
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			velocity.z = move_toward(velocity.z, 0, SPEED)

		move_and_slide()

func shoot():
	munition -= 1
	can_shoot = false
	contagem.text = str(munition) + " Tiros"
	hand.play("shoot")
	$SomTiro.play()
	if shootway.is_colliding():
		var target = shootway.get_collider()
		if target.has_method("hit_damage"):
			target.hit_damage()
	await hand.animation_finished
	
	if munition > 0:
		can_shoot = true
	hand.play("idle")

func reload():
	$SomRecarga.play()
	hand.play("reload")
	can_shoot = false
	contagem.text = "3 Tiros"
	await hand.animation_finished
	hand.play("idle")
	can_shoot = true
	munition = 3

func damage():
	life -= 1
	contagem2.text = str(life)+" Vida"
	if life == 0:
		alive = false
		$PlayerUI/Aim/AimIcon.hide()
		$PlayerUI/Morte/Label.show()
