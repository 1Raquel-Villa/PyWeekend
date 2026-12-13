extends CharacterBody2D

@export var speed: float = 150.0

var current_dir = "down"
var puede_moverse: bool = true

@onready var anim = $AnimatedSprite2D


func _physics_process(_delta: float) -> void:

	if not puede_moverse:
		velocity = Vector2.ZERO
		play_anim(0)
		return

	var direccion = Vector2.ZERO

	if Input.is_physical_key_pressed(KEY_D) or Input.is_action_pressed("ui_right"):
		direccion.x += 1

	if Input.is_physical_key_pressed(KEY_A) or Input.is_action_pressed("ui_left"):
		direccion.x -= 1

	if Input.is_physical_key_pressed(KEY_S) or Input.is_action_pressed("ui_down"):
		direccion.y += 1

	if Input.is_physical_key_pressed(KEY_W) or Input.is_action_pressed("ui_up"):
		direccion.y -= 1

	if direccion != Vector2.ZERO:

		if abs(direccion.x) > abs(direccion.y):
			if direccion.x > 0:
				current_dir = "right"
			else:
				current_dir = "left"
		else:
			if direccion.y > 0:
				current_dir = "down"
			else:
				current_dir = "up"

		velocity = direccion.normalized() * speed
		play_anim(1)

	else:
		velocity = Vector2.ZERO
		play_anim(0)

	move_and_slide()


func play_anim(movement: int) -> void:

	anim.flip_h = false

	if movement == 0:
		anim.play("Padre-frente")
		return

	match current_dir:
		"right":
			anim.play("Padre-Derecha")

		"left":
			anim.play("Padre-Izquierda")

		"up":
			anim.play("Padre-Arriba")

		"down":
			anim.play("Padre-Abajo")
