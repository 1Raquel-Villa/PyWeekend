extends Node2D

@onready var jugador: CharacterBody2D = $Ninuo
@onready var punto_tiendas: Marker2D = $PuntoDesdeTiendas

func _ready() -> void:
	print("Al entrar a calle_casas, punto_aparicion es: ", Global.punto_aparicion)
	if Global.punto_aparicion == "desde_tiendas":
		await get_tree().process_frame
		jugador.global_position = punto_tiendas.global_position
		Global.punto_aparicion = ""
