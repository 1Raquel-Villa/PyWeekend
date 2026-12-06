extends Area2D

@export var imagen_abierta: Texture2D
@export var imagen_cerrada: Texture2D

@onready var fondo = $"../fondo"
@onready var colision = $barrera/CollisionShape2D
@onready var mensaje = $mensaje
@onready var jugador = $"../Ninuo"

var abierto: bool = true
var jugador_cerca: bool = false

func _ready():
	if imagen_abierta:
		fondo.texture = imagen_abierta
	colision.disabled = true
	mensaje.hide()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body == jugador or body is CharacterBody2D:
		jugador_cerca = true

func _on_body_exited(body: Node2D) -> void:
	if body == jugador or body is CharacterBody2D:
		jugador_cerca = false
		mensaje.hide()

func _physics_process(_delta):
	if $"../dialogos".activo:
		mensaje.hide()
		return

	mensaje.visible = jugador_cerca

	if abierto:
		mensaje.text = "[E] Cerrar portón"
	else:
		mensaje.text = "[E] Abrir portón"

	if jugador_cerca and (Input.is_action_just_pressed("interactuar") or Input.is_key_pressed(KEY_E)):
		cambiar_porton()

func cambiar_porton():
	if abierto:
		if abs(jugador.global_position.y - global_position.y) < 30:
			return
		abierto = false
		if imagen_cerrada:
			fondo.texture = imagen_cerrada
		colision.set_deferred("disabled", false)
	else:
		abierto = true
		if imagen_abierta:
			fondo.texture = imagen_abierta
		colision.set_deferred("disabled", true)
