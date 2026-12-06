extends CharacterBody2D

@export var velocidad: float = 150.0
var puede_moverse: bool = true

@onready var animacion: AnimatedSprite2D = find_child("AnimatedSprite2D", true, false)
@onready var sonido_pasos: AudioStreamPlayer2D = find_child("SonidoPasos", true, false)
func _ready() -> void:
	if animacion == null:
		for hijo in get_children():
			if hijo is AnimatedSprite2D:
				animacion = hijo
				break

func _physics_process(_delta: float) -> void:
	if not puede_moverse:
		velocity = Vector2.ZERO
		if animacion:
			animacion.play("De frente")
		return

	var direccion := Vector2.ZERO
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		direccion.x += 1
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		direccion.x -= 1
	if Input.is_key_pressed(KEY_DOWN) or Input.is_key_pressed(KEY_S):
		direccion.y += 1
	if Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W):
		direccion.y -= 1
	if sonido_pasos:
		if direccion != Vector2.ZERO:
			if not sonido_pasos.playing:
				sonido_pasos.play()
		else:
			sonido_pasos.stop()
			
	direccion = direccion.normalized()
	velocity = direccion * velocidad
	move_and_slide()
	actualizar_animacion(direccion)

func actualizar_animacion(direccion: Vector2) -> void:
	if animacion == null:
		return
	if direccion == Vector2.ZERO:
		animacion.play("De frente")
	elif abs(direccion.x) > abs(direccion.y):
		if direccion.x > 0:
			animacion.play("Movimiento Derecha")
		else:
			animacion.play("Movimiento Izquierda")
	else:
		if direccion.y > 0:
			animacion.play("Movimiento Abajo")
		else:
			animacion.play("Movimiento Arriba")
