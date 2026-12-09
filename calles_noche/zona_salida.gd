extends Area2D

@export var escena_salida: String = "res://calles_noche/tu_escena_calle.tscn"

@onready var etiqueta: Label = $Label
var jugador_cerca: bool = false

func _ready() -> void:
	if etiqueta != null:
		etiqueta.visible = false
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.name == "Padre" or body.is_in_group("jugador"):
		jugador_cerca = true
		if etiqueta != null:
			etiqueta.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body.name == "Padre" or body.is_in_group("jugador"):
		jugador_cerca = false
		if etiqueta != null:
			etiqueta.visible = false

func _process(_delta: float) -> void:
	if jugador_cerca and (Input.is_action_just_pressed("ui_accept") or Input.is_key_pressed(KEY_E)):
		print("Saliendo de la casa...")
		if escena_salida != "":
			get_tree().change_scene_to_file(escena_salida)
