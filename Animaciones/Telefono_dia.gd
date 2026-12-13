extends Area2D

@export_group("Retratos Diálogo")
@export var retrato_padre_normal: Texture2D
@export var retrato_padre_enojado: Texture2D
@export var retrato_secretaria: Texture2D

@export_group("Siguiente Escena (Sala de Noche)")
@export_file("*.tscn") var escena_sala_noche: String

@onready var sonido_timbre: AudioStreamPlayer2D = find_child("SonidoTimbre", true, false)
@onready var cartel: Label = $Label

var jugador_cerca: bool = false
var jugador_ref: CharacterBody2D = null
var llamada_contestada: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	cartel.text = "[E] Contestar"
	cartel.label_settings = null
	cartel.position = Vector2(-120, -90)
	cartel.size = Vector2(240, 40)
	cartel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cartel.add_theme_font_size_override("font_size", 28)
	cartel.add_theme_color_override("font_color", Color.WHITE)
	cartel.add_theme_color_override("font_outline_color", Color.BLACK)
	cartel.add_theme_constant_override("outline_size", 6)
	cartel.z_index = 10
	cartel.hide()

	if sonido_timbre and sonido_timbre.stream:
		sonido_timbre.play()


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and not llamada_contestada:
		jugador_cerca = true
		jugador_ref = body
		cartel.show()


func _on_body_exited(body: Node2D) -> void:
	if body == jugador_ref:
		jugador_cerca = false
		cartel.hide()


func _unhandled_input(event: InputEvent) -> void:
	if not jugador_cerca or llamada_contestada:
		return

	if SistemaDe_dialogo.activo:
		return

	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		get_viewport().set_input_as_handled()
		contestar_llamada(SistemaDe_dialogo)


func contestar_llamada(sistema: Node) -> void:
	llamada_contestada = true
	cartel.hide()

	var hud = get_parent().find_child("HUD", true, false)

	if hud:
		hud.ocultar_hud()

	if sonido_timbre:
		sonido_timbre.stop()

	var conversacion = [
		{
			"nombre": "Papá",
			"texto": "¿Aló? Buenas tardes, ¿con quién hablo?",
			"lado": "izq",
			"retrato": retrato_padre_normal
		},
		{
			"nombre": "Secretaria",
			"texto": "Buenas tardes, señor. Le llamamos de la escuela. José no ha asistido a clases el día de hoy.",
			"lado": "der",
			"retrato": retrato_secretaria
		},
		{
			"nombre": "Papá",
			"texto": "¿Cómo que no asistió? Salió temprano de casa...",
			"lado": "izq",
			"retrato": retrato_padre_enojado
		},
		{
			"nombre": "Secretaria",
			"texto": "Sus compañeros Camila y Mateo tampoco han venido. Pensamos que usted podría saber algo.",
			"lado": "der",
			"retrato": retrato_secretaria
		},
		{
			"nombre": "Papá",
			"texto": "Entiendo... Gracias por avisarme.",
			"lado": "izq"
		},
		{
			"nombre": "Papá",
			"texto": "Seguro se escaparon de clases. Ya regresará cuando tenga hambre.",
			"lado": "izq"
		}
	]

	sistema.iniciar_dialogo(conversacion, jugador_ref)
	await sistema.dialogo_terminado

	jugador_ref.puede_moverse = false

	await get_tree().create_timer(0.8).timeout
	pasar_a_la_noche()


func pasar_a_la_noche() -> void:
	if escena_sala_noche.is_empty() or not ResourceLoader.exists(escena_sala_noche):
		push_error("No se encuentra la escena de noche.")
		llamada_contestada = false
		jugador_ref.puede_moverse = true
		cartel.visible = jugador_cerca
		var hud = get_parent().find_child("HUD", true, false)
		if hud:
			hud.show()
		return

	var capa = CanvasLayer.new()
	capa.layer = 20
	add_child(capa)

	var telon = ColorRect.new()
	telon.color = Color.BLACK
	telon.modulate.a = 0.0
	capa.add_child(telon)
	telon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var texto = Label.new()
	texto.text = "Varias horas después..."
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	texto.add_theme_font_size_override("font_size", 32)
	texto.modulate.a = 0.0
	capa.add_child(texto)
	texto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var tween = create_tween()
	tween.tween_property(telon, "modulate:a", 1.0, 1.0)
	tween.tween_property(texto, "modulate:a", 1.0, 0.6)
	tween.tween_interval(2.0)
	tween.tween_property(texto, "modulate:a", 0.0, 0.6)

	await tween.finished

	get_tree().change_scene_to_file(escena_sala_noche)
