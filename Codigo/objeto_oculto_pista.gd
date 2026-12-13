extends Area2D

@export var nombre_objeto: String = "Llave de la Escuela"
@export var icono_inventario: Texture2D
@export_multiline var descripcion_inventario: String = "Una llave oxidada escondida entre el biciparqueadero."
@export_multiline var pensamiento_al_encontrar: String = "¡Aquí está! Alguien dejó una llave escondida entre el biciparqueadero."
@export var retrato_padre: Texture2D
@export var texto_cartel_cerca: String = "[E] Revisar biciparqueadero"
@export var nueva_mision_al_recoger: String = ""

var jugador_cerca: bool = false
var jugador_ref: CharacterBody2D = null
var recogido: bool = false
var cartel: Label

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	# Oculta el sprite del objeto para que esté escondido en el escenario
	for hijo in get_children():
		if hijo is Sprite2D:
			hijo.visible = false
	
	cartel = Label.new()
	cartel.text = texto_cartel_cerca
	cartel.top_level = true
	cartel.size = Vector2(300, 40)
	cartel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cartel.add_theme_font_size_override("font_size", 24)
	cartel.add_theme_color_override("font_color", Color.WHITE)
	cartel.add_theme_color_override("font_outline_color", Color.BLACK)
	cartel.add_theme_constant_override("outline_size", 6)
	cartel.z_index = 20
	add_child(cartel)
	cartel.global_position = global_position + Vector2(-150, -90)
	cartel.hide()


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and not recogido:
		jugador_cerca = true
		jugador_ref = body
		cartel.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		jugador_cerca = false
		cartel.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if not jugador_cerca or recogido:
		return

	if SistemaDe_dialogo.activo:
		return

	if not is_instance_valid(jugador_ref):
		return

	if not jugador_ref.puede_moverse:
		return

	if event.is_action_pressed("interactuar") and not event.is_echo():
		get_viewport().set_input_as_handled()
		recoger_pista()


func recoger_pista() -> void:
	var inv = get_node_or_null("/root/InventarioGlobal")
	if inv and not inv.agregar_objeto(nombre_objeto, icono_inventario, descripcion_inventario, pensamiento_al_encontrar, retrato_padre):
		var sistema = get_node_or_null("/root/SistemaDe_dialogo")
		if sistema:
			sistema.iniciar_dialogo([
				{"nombre": "Papá", "texto": "Tengo los bolsillos lleno. Debo botar algo antes de recoger esto.", "lado": "izq", "retrato": retrato_padre}
			], jugador_ref)
		return
	
	recogido = true
	cartel.visible = false
	
	var sistema = get_node_or_null("/root/SistemaDe_dialogo")
	if sistema:
		sistema.iniciar_dialogo([
			{"nombre": "Papá", "texto": pensamiento_al_encontrar, "lado": "izq", "retrato": retrato_padre}
		], jugador_ref)
		await sistema.dialogo_terminado
	
	if get_parent().has_method("actualizar_objetivos"):
		get_parent().actualizar_objetivos()

	elif nueva_mision_al_recoger != "":
		var tarea = get_parent().find_child("Tarea", true, false)
		if tarea:
			tarea.text = nueva_mision_al_recoger
