extends Area2D

@onready var jugador = $"../Ninuo"
var cambiando: bool = false

func _ready():
	body_entered.connect(entrar_bosque)

func entrar_bosque(cuerpo):
	if cuerpo != jugador or cambiando:
		return
	
	# Verifica que ya hayas hablado con tus amigos y te estén siguiendo
	var siguiendo_alguno := false
	for nodo in get_parent().get_children():
		if "siguiendo" in nodo and nodo.siguiendo:
			siguiendo_alguno = true
			break
	
	if not siguiendo_alguno:
		return
	
	cambiando = true
	get_tree().call_deferred("change_scene_to_file", "res://Animaciones/EscenaEscuela/bosque.tscn")
