extends CharacterBody2D

@export var speed: float = 180.0

var puede_moverse: bool = true
var current_dir = "down"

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

	if Input.is_physical_key_pressed(KEY_W) or Input.is_action_pressed("ui_up"):
		direccion.y -= 1

	if Input.is_physical_key_pressed(KEY_S) or Input.is_action_pressed("ui_down"):
		direccion.y += 1

	if direccion != Vector2.ZERO:
		if abs(direccion.x) > abs(direccion.y):
			current_dir = "right" if direccion.x > 0 else "left"
		else:
			current_dir = "down" if direccion.y > 0 else "up"

		velocity = direccion.normalized() * speed
		play_anim(1)
	else:
		velocity = Vector2.ZERO
		play_anim(0)

	move_and_slide()


func play_anim(movement: int) -> void:
	anim.flip_h = false

	match current_dir:
		"right":
			anim.play("Adelante" if movement == 1 else "Default_adelante")
		"left":
			anim.play("Atrás" if movement == 1 else "Default_atrás")
		"up":
			anim.play("Arriba" if movement == 1 else "Default_arriba")
		"down":
			anim.play("Abajo" if movement == 1 else "Default")
