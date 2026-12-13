extends CharacterBody2D

@onready var jugador = get_parent().get_node("Padre")

var cartel: Label
var conversando: bool = false

@export var distancia_interaccion: float = 140.0


func _ready() -> void:
	cartel = Label.new()
	cartel.text = "[F] Hablar"
	cartel.top_level = true
	cartel.size = Vector2(240, 40)
	cartel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cartel.add_theme_font_size_override("font_size", 28)
	cartel.add_theme_color_override("font_color", Color.WHITE)
	cartel.add_theme_color_override("font_outline_color", Color.BLACK)
	cartel.add_theme_constant_override("outline_size", 6)
	cartel.z_index = 20
	add_child(cartel)
	cartel.global_position = global_position + Vector2(-120, -110)
	cartel.hide()

	actualizar_objetivo.call_deferred()


func _process(_delta: float) -> void:
	var distancia = global_position.distance_to(jugador.global_position)

	cartel.visible = (
		distancia <= distancia_interaccion
		and Global.libro_leido
		and not conversando
		and not Global.anciano_escuchado
		and not SistemaDe_dialogo.activo
	)



func _input(event: InputEvent) -> void:
	if not cartel.visible:
		return

	if conversando or Global.anciano_escuchado:
		return

	if not Global.libro_leido:
		return

	if SistemaDe_dialogo.activo:
		return

	if not jugador.puede_moverse:
		return

	if event is InputEventKey:
		if event.pressed and not event.echo and event.physical_keycode == KEY_F:
			get_viewport().set_input_as_handled()
			iniciar_conversacion()


func iniciar_conversacion() -> void:
	conversando = true
	cartel.hide()

	SistemaDe_dialogo.iniciar_dialogo([
		{"nombre": "Papá", "texto": "Disculpe, estoy buscando a mi hijo desaparecido.", "lado": "ninguno"},
		{"nombre": "Papá", "texto": "He leído sobre La Tunda y un ritual que podría romper su hechizo.", "lado": "ninguno"},
		{"nombre": "Anciano", "texto": "La Tunda... Hacía tiempo que no escuchaba ese nombre.", "lado": "ninguno"},
		{"nombre": "Papá", "texto": "¿Sabe cómo realizar ese ritual? Por favor, necesito su ayuda.", "lado": "ninguno"},
		{"nombre": "Anciano", "texto": "Conozco el ritual, pero no puedo prometerle que funcione.", "lado": "ninguno"},
		{"nombre": "Papá", "texto": "No me importa. Tengo que intentarlo.", "lado": "ninguno"},
		{"nombre": "Anciano", "texto": "Está bien. Acompáñeme.", "lado": "ninguno"}
	], jugador)


	await SistemaDe_dialogo.dialogo_terminado

	Global.anciano_escuchado = true
	Global.biblioteca_habilitada = true
	actualizar_objetivo()

	ir_a_casa_culto()


func actualizar_objetivo() -> void:
	var hud = get_parent().get_node_or_null("Objetivos")

	if not hud:
		return

	if Global.anciano_escuchado:
		hud.actualizar_objetivo("Realiza el ritual")
	elif Global.libro_leido:
		hud.actualizar_objetivo("Habla con el anciano")
	elif Global.biblioteca_habilitada:
		hud.actualizar_objetivo("Entra en la biblioteca")
	else:
		hud.actualizar_objetivo("Ve a la escuela")

func ir_a_casa_culto() -> void:
	jugador.puede_moverse = false

	var capa = CanvasLayer.new()
	capa.layer = 20
	add_child(capa)

	var telon = ColorRect.new()
	telon.color = Color(0, 0, 0, 0)
	capa.add_child(telon)
	telon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var texto = Label.new()
	texto.text = "Un rato después..."
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	texto.add_theme_font_size_override("font_size", 32)
	texto.modulate.a = 0.0
	capa.add_child(texto)
	texto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var tween = create_tween()
	tween.tween_property(telon, "color:a", 1.0, 1.0)
	tween.tween_property(texto, "modulate:a", 1.0, 0.6)
	tween.tween_interval(2.0)
	tween.tween_property(texto, "modulate:a", 0.0, 0.6)

	await tween.finished

	var error = get_tree().change_scene_to_file(
		"res://calles_noche/casa_culto.tscn"
	)

	if error != OK:
		capa.queue_free()
		jugador.puede_moverse = true
		Global.anciano_escuchado = false
		conversando = false
		actualizar_objetivo()
