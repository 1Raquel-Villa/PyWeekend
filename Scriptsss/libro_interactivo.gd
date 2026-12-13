extends Area2D

var jugador_cerca: bool = false
var inspeccionando: bool = false
var pausa_anterior: bool = false
var pagina_abierta: bool = false

@onready var aviso: Label = $TextoLibro
@onready var vista: CanvasLayer = $VistaLibro
@onready var pantalla_original: Control = $VistaLibro/Pantalla
@onready var textura_portada = $VistaLibro/Pantalla/Centro/LibroGrande.texture

var pantalla: Control
var portada: TextureRect
var pagina: PanelContainer
var indicacion: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	pantalla_original.hide()

	aviso.text = "[E] Examinar libro"
	aviso.label_settings = null
	aviso.position = Vector2(320, -355)
	aviso.size = Vector2(240, 40)
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aviso.add_theme_font_size_override("font_size", 28)
	aviso.add_theme_color_override("font_color", Color.WHITE)
	aviso.add_theme_color_override("font_outline_color", Color.BLACK)
	aviso.add_theme_constant_override("outline_size", 6)
	aviso.z_index = 20
	aviso.hide()

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)

	crear_interfaz()


func crear_interfaz() -> void:
	pantalla = Control.new()
	vista.add_child(pantalla)
	pantalla.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var sombra = ColorRect.new()
	sombra.color = Color(0, 0, 0, 0.8)
	pantalla.add_child(sombra)
	sombra.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var centro = CenterContainer.new()
	pantalla.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var contenido = VBoxContainer.new()
	contenido.add_theme_constant_override("separation", 20)
	centro.add_child(contenido)

	portada = TextureRect.new()
	portada.texture = textura_portada
	portada.custom_minimum_size = Vector2(320, 400)
	portada.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portada.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	contenido.add_child(portada)

	pagina = PanelContainer.new()
	contenido.add_child(pagina)

	var estilo = StyleBoxFlat.new()
	estilo.bg_color = Color("#E7D5B4")
	estilo.set_corner_radius_all(8)
	estilo.set_content_margin_all(25)
	pagina.add_theme_stylebox_override("panel", estilo)

	var textos = VBoxContainer.new()
	textos.add_theme_constant_override("separation", 20)
	pagina.add_child(textos)

	var titulo = Label.new()
	titulo.text = "LA TUNDA"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 36)
	titulo.add_theme_color_override("font_color", Color("#523522"))
	textos.add_child(titulo)

	var lectura = Label.new()
	lectura.custom_minimum_size.x = 570
	lectura.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lectura.add_theme_font_size_override("font_size", 23)
	lectura.add_theme_color_override("font_color", Color("#493827"))

	lectura.text = "Una criatura que habita en los bosques de Esmeraldas. Puede adoptar la apariencia de nuestros seres queridos para engañarnos y conducirnos hacia lo profundo del monte.\n\nSus víctimas permanecen bajo un extraño hechizo conocido como entundamiento.\n\nLos antiguos habitantes recurrían a rituales, cantos e instrumentos tradicionales para liberarlas."

	textos.add_child(lectura)

	indicacion = Label.new()
	indicacion.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	indicacion.add_theme_font_size_override("font_size", 22)
	contenido.add_child(indicacion)

	pantalla.hide()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		jugador_cerca = true


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("jugador"):
		jugador_cerca = false
		aviso.hide()


func _process(_delta: float) -> void:
	aviso.visible = (
		jugador_cerca
		and Global.bibliotecario_escuchado
		and not inspeccionando
		and not SistemaDe_dialogo.activo
	)


func _input(event: InputEvent) -> void:
	if event.is_echo():
		return

	if inspeccionando:
		if event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			cerrar_libro(false)
			return

		if event.is_action_pressed("interactuar"):
			get_viewport().set_input_as_handled()

			if not pagina_abierta:
				abrir_pagina()
			else:
				cerrar_libro(true)

	elif aviso.visible and event.is_action_pressed("interactuar"):
		get_viewport().set_input_as_handled()
		abrir_libro()


func abrir_libro() -> void:
	inspeccionando = true
	pagina_abierta = false

	aviso.hide()
	portada.show()
	pagina.hide()
	indicacion.text = "[E] Abrir libro"

	pausa_anterior = get_tree().paused
	get_tree().paused = true

	pantalla.modulate.a = 0.0
	pantalla.show()

	var tween = create_tween()
	tween.tween_property(pantalla, "modulate:a", 1.0, 0.35)


func abrir_pagina() -> void:
	pagina_abierta = true
	portada.hide()
	pagina.show()
	indicacion.text = "[E] Terminar lectura"


func cerrar_libro(lectura_completada: bool) -> void:
	pantalla.hide()
	inspeccionando = false
	get_tree().paused = pausa_anterior

	if lectura_completada:
		Global.libro_leido = true

		var hud = get_tree().current_scene.get_node_or_null("Objetivos")

		if hud:
			hud.actualizar_objetivo("Busca al anciano")


func _exit_tree() -> void:
	if inspeccionando:
		get_tree().paused = pausa_anterior
