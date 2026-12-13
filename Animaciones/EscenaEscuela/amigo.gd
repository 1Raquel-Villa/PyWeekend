extends CharacterBody2D

@export var nombre: String = "Amigo"
@export var dialogo: String = "¿Y si vamos al bosque?"
@export var velocidad: float = 180.0
@export var distancia: float = 45.0
@export var objetivo: Node2D

@onready var interaccion = $interaccion
@onready var mensaje = $mensaje
@onready var dialogos = $"../dialogos"
@onready var jugador = $"../jugadorPrueba"

func _ready():
	mensaje.text = "[F] Hablar"
	mensaje.hide()

func _physics_process(_delta):

	if dialogos.amigos_siguiendo:
		mensaje.hide()
		seguir_objetivo()
		return

	var jugador_cerca = jugador in interaccion.get_overlapping_bodies()

	mensaje.visible = jugador_cerca and not dialogos.activo

func seguir_objetivo():

	if dialogos.activo or objetivo == null:
		velocity = Vector2.ZERO
		return

	var diferencia = objetivo.global_position - global_position

	if diferencia.length() > distancia:
		velocity = diferencia.normalized() * velocidad
	else:
		velocity = Vector2.ZERO

	move_and_slide()

func _unhandled_input(event):

	if dialogos.amigos_siguiendo:
		return

	if mensaje.visible and not dialogos.activo:
		if event.is_action_pressed("hablar") and not event.is_echo():

			dialogos.iniciar_conversacion([
				["Amigo 1", "Ñaños Confirmen! ¿Y si nos fugamos a clases hoy?"],
				["José", "Tú eres como loco ¿verdad? ¿Y si nos descubren?"],
				["Amigo 2", "Conozco un lugar detrás del colegio. Podemos ir a explorar."],
				["José", "¿Al bosque? Mi mami decía que era peligroso."],
				["Amigo 1", "¿Acaso eres zorro? Regresaremos antes de que alguien se dé cuenta."],
				["José", "Está bien... Vamos."]
			])

			get_viewport().set_input_as_handled()
