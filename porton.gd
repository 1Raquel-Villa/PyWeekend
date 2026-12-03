extends Area2D

@export var imagen_abierta: Texture2D
@export var imagen_cerrada: Texture2D

@onready var fondo = $"../fondo"
@onready var colision = $barrera/CollisionShape2D
@onready var mensaje = $mensaje
@onready var jugador = $"../jugadorPrueba"

var abierto: bool = true

func _ready():
	fondo.texture = imagen_abierta
	colision.disabled = true
	mensaje.hide()

func _physics_process(_delta):
	if $"../dialogos".activo:
		mensaje.hide()
		return
	var cerca = jugador in get_overlapping_bodies()

	mensaje.visible = cerca

	if abierto:
		mensaje.text = "[E] Cerrar portón"
	else:
		mensaje.text = "[E] Abrir portón"

	if cerca and Input.is_action_just_pressed("interactuar"):
		cambiar_porton()

func cambiar_porton():
	if abierto:
		if abs(jugador.global_position.y - global_position.y) < 30:
			return

		abierto = false
		fondo.texture = imagen_cerrada
		colision.set_deferred("disabled", false)

	else:
		abierto = true
		fondo.texture = imagen_abierta
		colision.set_deferred("disabled", true)
