extends Area2D

@export var retrato_padre_desesperado: Texture2D

var jugador_cerca: bool = false
var jugador_ref: CharacterBody2D = null
var cartel: Label = null

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	cartel = Label.new()
	cartel.text = "[E] Ver hora"
	cartel.position = Vector2(-40, -45)
	cartel.visible = false
	add_child(cartel)

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and get_parent().paso_actual == 2:
		jugador_cerca = true
		jugador_ref = body
		cartel.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		jugador_cerca = false
		cartel.visible = false

func _process(_delta: float) -> void:
	if jugador_cerca and get_parent().paso_actual == 2 and Input.is_key_pressed(KEY_E):
		var sistema = get_node_or_null("/root/SistemaDe_dialogo")
		if sistema != null and not sistema.activo:
			mirar_reloj(sistema)
	get_parent().avanzar_paso(3, "Sal rápido hacia la escuela.")
	

func mirar_reloj(sistema: Node) -> void:
	cartel.visible = false
	var hud = get_parent().find_child("HUD", true, false)
	if hud:
		hud.visible = false
	
	var conversacion := [
		{"nombre": "Papá", "texto": "¡Ya son más de las ocho de la noche! Es imposible que sigan jugando por ahí.", "lado": "izq", "retrato": retrato_padre_desesperado},
		{"nombre": "Papá", "texto": "Tengo que salir a buscarlos ahora mismo. Empezaré por la escuela y sus alrededores.", "lado": "izq", "retrato": retrato_padre_desesperado}
	]
	
	sistema.iniciar_dialogo(conversacion, jugador_ref)
	await sistema.dialogo_terminado
	
	get_parent().avanzar_paso(3, "Sal de la casa hacia la escuela.")
