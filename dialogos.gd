extends CanvasLayer

@onready var caja = $caja
@onready var nombre = $caja/nombre
@onready var texto = $caja/texto
@onready var jugador = $"../jugadorPrueba"
@onready var mision = $objetivos/mision

var activo: bool = false
@export var amigos_siguiendo: bool = false
var conversaciones: Array = []
var indice: int = 0

signal conversacion_terminada

func _ready():
	caja.hide()

func mostrar_dialogo(personaje: String, contenido: String):
	iniciar_conversacion([[personaje, contenido]])

func iniciar_conversacion(lineas: Array):
	if activo or lineas.is_empty():
		return

	conversaciones = lineas
	indice = 0
	activo = true

	jugador.velocity = Vector2.ZERO
	jugador.set_physics_process(false)

	caja.show()
	mostrar_linea()

func mostrar_linea():
	nombre.text = conversaciones[indice][0]
	texto.text = conversaciones[indice][1]

func _input(event):
	if activo and event.is_action_pressed("interactuar"):
		if not event.is_echo():
			indice += 1

			if indice >= conversaciones.size():
				cerrar_dialogo()
			else:
				mostrar_linea()

		get_viewport().set_input_as_handled()

func cerrar_dialogo():
	activo = false
	caja.hide()
	jugador.set_physics_process(true)

	if not amigos_siguiendo:
		amigos_siguiendo = true
		mision.text = "Ve al bosque con tus amigos."

	conversacion_terminada.emit()
