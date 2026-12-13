extends StaticBody2D

@export_group("Retratos del Padre")
@export var padre_normal: Texture2D
@export var padre_enojado: Texture2D

@export_group("Retratos de José")
@export var nino_normal: Texture2D
@export var nino_triste_o_molesto: Texture2D

var zona_interaccion: Area2D = null
var cartel_hablar: Label = null

var jugador_cerca: bool = false
var jugador_ref: CharacterBody2D = null
var discusion_completada: bool = false

func _ready() -> void:
	zona_interaccion = find_child("ZonaInteración", true, false) as Area2D
	cartel_hablar = find_child("CartelHablar", true, false) as Label

	if cartel_hablar:
		cartel_hablar.text = "[F] Hablar"
		cartel_hablar.label_settings = null
		cartel_hablar.position = Vector2(-100, -200)
		cartel_hablar.size = Vector2(200, 40)
		cartel_hablar.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cartel_hablar.add_theme_font_size_override("font_size", 28)
		cartel_hablar.add_theme_color_override("font_color", Color.WHITE)
		cartel_hablar.add_theme_color_override("font_outline_color", Color.BLACK)
		cartel_hablar.add_theme_constant_override("outline_size", 6)
		cartel_hablar.z_index = 10
		cartel_hablar.hide()

	if zona_interaccion:
		zona_interaccion.body_entered.connect(_on_body_entered)
		zona_interaccion.body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		jugador_cerca = true
		jugador_ref = body
		cartel_hablar.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		jugador_cerca = false
		cartel_hablar.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if jugador_cerca and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F:
		var dialogo = get_node_or_null("/root/SistemaDe_dialogo")
		if dialogo == null:
			push_warning("Falta añadir SistemaDe_dialogo.tscn en Proyecto -> Configuración del proyecto -> Globales")
			return
		
		if not dialogo.activo:
			get_viewport().set_input_as_handled()
			iniciar_discusion(dialogo)

func iniciar_discusion(dialogo: Node) -> void:
	cartel_hablar.visible = false
	
	var dialogo_discusion := [
		{
			"nombre": "Papá",
			"texto": "¿Qué haces todavía aquí? Ya te dije que no estés tocando esas cosas viejas.",
			"lado": "der",
			"retrato": padre_enojado
		},
		{
			"nombre": "José",
			"texto": "Solo estaba viendo la foto de mamá... Si que molestas.",
			"lado": "izq",
			"retrato": nino_triste_o_molesto
		},
		{
			"nombre": "Papá",
			"texto": "¡No tenemos tiempo para esto! Vas a llegar tarde a la escuela, sal de una vez.",
			"lado": "der",
			"retrato": padre_enojado
		},
		{
			"nombre": "José",
			"texto": "¡Está bien, ya me voy!",
			"lado": "izq",
			"retrato": nino_triste_o_molesto
		}
	]
	
	dialogo.iniciar_dialogo(dialogo_discusion, jugador_ref)
	await dialogo.dialogo_terminado
	
	discusion_completada = true
	if jugador_cerca:
		cartel_hablar.visible = true
