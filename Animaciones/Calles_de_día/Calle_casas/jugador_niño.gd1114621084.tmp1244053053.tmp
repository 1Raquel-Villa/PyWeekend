extends CharacterBody2D

@export var velocidad: float = 150.0
var puede_moverse: bool = true

# Busca automáticamente el nodo AnimatedSprite2D dentro de Ninuo
@onready var animacion: AnimatedSprite2D = find_child("AnimatedSprite2D", true, false)

func _ready() -> void:
	# Si le cambiaste el nombre al nodo, lo busca por su tipo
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


func _on_puerta_casa_azul_body_entered(body: Node2D) -> void:
	pass # Replace with function body.


func _on_puerta_casa_azul_body_exited(body: Node2D) -> void:
	pass # Replace with function body.
