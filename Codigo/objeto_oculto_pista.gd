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
	cartel.position = Vector2(-55, -45)
	cartel.visible = false
	add_child(cartel)

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and not recogido:
		jugador_cerca = true
		jugador_ref = body
		cartel.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		jugador_cerca = false
		cartel.visible = false

func _process(_delta: float) -> void:
	if jugador_cerca and not recogido and Input.is_key_pressed(KEY_E):
		var sistema = get_node_or_null("/root/SistemaDe_dialogo")
		if sistema and sistema.activo:
			return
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
	
	if nueva_mision_al_recoger != "":
		var tarea = get_parent().find_child("Tarea", true, false)
		if tarea:
			tarea.text = nueva_mision_al_recoger
