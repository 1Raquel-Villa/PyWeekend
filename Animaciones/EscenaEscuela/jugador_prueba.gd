extends CharacterBody2D

@export var velocidad: float = 180.0

func _physics_process(_delta):
	# Controles exclusivos de escena 2; no modifica el Input Map compartido.
	var direccion := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A):
		direccion.x -= 1
	if Input.is_physical_key_pressed(KEY_D):
		direccion.x += 1
	if Input.is_physical_key_pressed(KEY_W):
		direccion.y -= 1
	if Input.is_physical_key_pressed(KEY_S):
		direccion.y += 1
	direccion = direccion.normalized()

	velocity = direccion * velocidad
	move_and_slide()
