extends Area2D

@onready var dialogos = $"../dialogos"
@onready var jugador = $"../jugadorPrueba"

var cambiando: bool = false

func _ready():
	body_entered.connect(entrar_bosque)

func entrar_bosque(cuerpo):

	if cuerpo != jugador:
		return

	if cambiando:
		return

	if not dialogos.amigos_siguiendo:
		return

	cambiando = true

	get_tree().call_deferred(
		"change_scene_to_file",
		"res://Animaciones/EscenaEscuela/bosque.tscn"
	)
