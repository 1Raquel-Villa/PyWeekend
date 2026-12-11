extends Area2D

# Arrastra aquí desde el Inspector la escena de la calle de tu compañera
@export_file("*.tscn") var escena_destino: String

# Si está marcado, obliga a hablar con el papá antes de poder salir
@export var requiere_hablar_con_papa: bool = true

var jugador_cerca: bool = false
var jugador_ref: CharacterBody2D = null
var cartel: Label = null
var cambiando_escena: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	# Crea el cartel "[E] Salir" automáticamente sobre la puerta
	cartel = Label.new()
	cartel.text = "[E] Salir"
	cartel.position = Vector2(-30, -45)
	cartel.visible = false
	add_child(cartel)

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		jugador_cerca = true
		jugador_ref = body
		cartel.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		jugador_cerca = false
		cartel.visible = false

func _process(_delta: float) -> void:
	if jugador_cerca and not cambiando_escena and Input.is_key_pressed(KEY_E):
		intentar_salir()

func intentar_salir() -> void:
	# Verifica si ya discutió con el papá (si la opción está activada)
	if requiere_hablar_con_papa:
		var papa = get_parent().find_child("NPC-Padre", true, false)
		if papa and "discusion_completada" in papa and not papa.discusion_completada:
			var dialogo = get_node_or_null("/root/SistemaDe_dialogo")
			if dialogo and not dialogo.activo:
				dialogo.iniciar_dialogo([
					{"nombre": "Ninuo", "texto": "Debería hablar con papá antes de irme a la escuela...", "lado": "ninguno"}
				], jugador_ref)
			return

	if escena_destino == "":
		push_warning("Falta asignar la escena de la calle en el Inspector de PuertaSalida.")
		return
	
	cambiando_escena = true
	cartel.visible = false
	
	# Avisa a la escena de la calle que el niño acaba de salir de la casa
	if has_node("/root/Global"):
		get_node("/root/Global").punto_aparicion = "desde_casa"
	
	# Hace un fundido a negro suave antes de cambiar a la calle
	var capa := CanvasLayer.new()
	capa.layer = 20
	var telon := ColorRect.new()
	telon.color = Color(0, 0, 0, 0)
	telon.size = Vector2(1152, 648)
	capa.add_child(telon)
	get_tree().root.add_child(capa)
	
	var tween := create_tween()
	tween.tween_property(telon, "color:a", 1.0, 0.4)
	await tween.finished
	
	# Cambia a la escena de la calle y limpia el telón
	Global.punto_aparicion = "desde_casa"
	get_tree().change_scene_to_file(escena_destino)
	capa.queue_free() 
