extends StaticBody2D

@export_group("Retratos del NPC")
@export var retrato_normal: Texture2D
@export var retrato_hablando: Texture2D

@export_group("Retratos del Padre")
@export var padre_normal: Texture2D

@onready var zona_interaccion: Area2D = $ZonaInteraccion
@onready var cartel_hablar: Label = $Cartel

var jugador_cerca: bool = false
var jugador_ref: CharacterBody2D = null
var hablado: bool = false
var conversando: bool = false


func _ready() -> void:
	cartel_hablar.text = "[F] Hablar"
	cartel_hablar.label_settings = null
	cartel_hablar.position = Vector2(-120, -200)
	cartel_hablar.size = Vector2(240, 40)
	cartel_hablar.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cartel_hablar.add_theme_font_size_override("font_size", 28)
	cartel_hablar.add_theme_color_override("font_color", Color.WHITE)
	cartel_hablar.add_theme_color_override("font_outline_color", Color.BLACK)
	cartel_hablar.add_theme_constant_override("outline_size", 6)
	cartel_hablar.z_index = 20
	cartel_hablar.hide()

	zona_interaccion.body_entered.connect(_on_body_entered)
	zona_interaccion.body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and body.is_in_group("jugador"):
		jugador_cerca = true
		jugador_ref = body

		if not hablado and not conversando:
			cartel_hablar.show()


func _on_body_exited(body: Node2D) -> void:
	if body == jugador_ref:
		jugador_cerca = false
		cartel_hablar.hide()


func _input(event: InputEvent) -> void:
	if not jugador_cerca or hablado or conversando:
		return

	if SistemaDe_dialogo.activo:
		return

	if not is_instance_valid(jugador_ref):
		return

	if event is InputEventKey:
		if event.pressed and not event.echo and event.physical_keycode == KEY_F:
			get_viewport().set_input_as_handled()
			iniciar_dialogo_npc(SistemaDe_dialogo)



func iniciar_dialogo_npc(dialogo: Node) -> void:
	conversando = true
	cartel_hablar.hide()

	var lineas: Array = [
		{"nombre": "Bibliotecario", "texto": "Buenos días. ¿En qué puedo ayudarle?", "lado": "der", "retrato": retrato_normal},
		{"nombre": "Papá", "texto": "Mi hijo desapareció ayer en el bosque junto a sus amigos.", "lado": "izq", "retrato": padre_normal},
		{"nombre": "Papá", "texto": "¿Sabe algo sobre las desapariciones de niños en el pueblo?", "lado": "izq"},
		{"nombre": "Bibliotecario", "texto": "No es el primero. Desde hace tiempo ocurren cosas extrañas en ese bosque.", "lado": "der"},
		{"nombre": "Bibliotecario", "texto": "Los habitantes más antiguos creen que se trata de La Tunda.", "lado": "der", "retrato": retrato_hablando},
		{"nombre": "Papá", "texto": "¿La Tunda? ¿Qué es eso?", "lado": "izq"},
		{"nombre": "Bibliotecario", "texto": "Una antigua leyenda. Tenemos un libro que habla sobre ella y los rituales utilizados para enfrentarla.", "lado": "der"},
		{"nombre": "Bibliotecario", "texto": "Puede encontrarlo en la sección de Historia.", "lado": "der"},
		{"nombre": "Papá", "texto": "Gracias. Haré lo que sea necesario para encontrar a mi hijo.", "lado": "izq"}
	]


	dialogo.iniciar_dialogo(lineas, jugador_ref)
	await dialogo.dialogo_terminado

	hablado = true
	conversando = false
	Global.bibliotecario_escuchado = true

	var hud = get_tree().current_scene.get_node_or_null("Objetivos")

	if hud:
		hud.actualizar_objetivo("Busca el libro de leyendas.")
