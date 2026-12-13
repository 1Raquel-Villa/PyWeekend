extends Node2D

@onready var padre = $Padre
@onready var jose = $Jose

var capa_telon: CanvasLayer
var telon: ColorRect
var texto: Label

func _ready() -> void:
	padre.puede_moverse = false
	padre.velocity = Vector2.ZERO

	jose.process_mode = Node.PROCESS_MODE_INHERIT
	jose.set_physics_process(false)
	jose.velocity = Vector2.ZERO
	jose.get_node("Movimiento_Ninuo").play("De frente")

	crear_pantalla()
	await cinematica_manana()

	await get_tree().create_timer(1.0).timeout
	await despedida_jose()

	await get_tree().create_timer(1.5).timeout
	await revelar_cicatriz()
	await get_tree().create_timer(1.5).timeout
	await pantalla_final()

func crear_pantalla() -> void:
	capa_telon = CanvasLayer.new()
	capa_telon.layer = 50
	add_child(capa_telon)

	telon = ColorRect.new()
	telon.color = Color.BLACK
	telon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa_telon.add_child(telon)
	telon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	texto = Label.new()
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	texto.add_theme_font_size_override("font_size", 34)
	texto.add_theme_color_override("font_color", Color.WHITE)
	texto.modulate.a = 0.0

	capa_telon.add_child(texto)
	texto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func cinematica_manana() -> void:
	texto.text = "A la mañana siguiente..."

	await get_tree().create_timer(0.8).timeout

	var animacion = create_tween()

	animacion.tween_property(texto, "modulate:a", 1.0, 1.2)
	animacion.tween_interval(2.0)
	animacion.tween_property(texto, "modulate:a", 0.0, 1.0)
	animacion.tween_interval(0.5)
	animacion.tween_property(telon, "color:a", 0.0, 2.5)

	await animacion.finished

	capa_telon.queue_free()

func despedida_jose() -> void:
	var retrato_padre = preload("res://personajes para dialogos/papa/PadreAliviado (1).png")
	var retrato_jose = preload("res://personajes para dialogos/niño/79 sin título_20261202234912.png")

	SistemaDe_dialogo.iniciar_dialogo([
		{"nombre": "José", "texto": "¡Papá! Ya me tengo que ir.", "lado": "izq", "retrato": retrato_jose},
		{"nombre": "Papá", "texto": "Espera, hijo. ¿No olvidas algo?", "lado": "der", "retrato": retrato_padre},
		{"nombre": "José", "texto": "¿Mi mochila?", "lado": "izq", "retrato": retrato_jose},
		{"nombre": "Papá", "texto": "No. Decirte que te quiero.", "lado": "der", "retrato": retrato_padre},
		{"nombre": "José", "texto": "¡Yo también te quiero, papá!", "lado": "izq", "retrato": retrato_jose},
		{"nombre": "Papá", "texto": "Cuídate mucho. Estaré aquí cuando regreses.", "lado": "der", "retrato": retrato_padre},
		{"nombre": "José", "texto": "¡Hasta luego!", "lado": "izq", "retrato": retrato_jose}
	])

	await SistemaDe_dialogo.dialogo_terminado

	var animacion_jose = jose.get_node("Movimiento_Ninuo")
	animacion_jose.play("Movimiento Abajo")

	var destino = $SalidaJose.global_position
	var duracion = jose.global_position.distance_to(destino) / 120.0

	var caminar = create_tween()
	caminar.tween_property(jose, "global_position", destino, duracion)

	await caminar.finished

	jose.queue_free()

func revelar_cicatriz() -> void:
	padre.puede_moverse = false
	padre.velocity = Vector2.ZERO

	var camara = get_viewport().get_camera_2d()

	# Acercamiento lento de la cámara
	if camara:
		var acercamiento = create_tween()
		acercamiento.tween_property(
			camara, "zoom", camara.zoom * 1.5, 3.0
		)
		await acercamiento.finished

	var retrato = preload("res://personajes para dialogos/papa/papá (confundido) (1).png")

	SistemaDe_dialogo.iniciar_dialogo([
		{"nombre": "Papá", "texto": "Qué extraño...", "lado": "der", "retrato": retrato},
		{"nombre": "Papá", "texto": "Pensé que todo había sido una pesadilla.", "lado": "der", "retrato": retrato},
		{"nombre": "Papá", "texto": "Pero esta cicatriz...", "lado": "der", "retrato": retrato},
		{"nombre": "Papá", "texto": "Entonces... realmente sucedió.", "lado": "der", "retrato": retrato},
		{"nombre": "Papá", "texto": "Esta vez no volveré a fallarte, José.", "lado": "der", "retrato": retrato}
	])

	await SistemaDe_dialogo.dialogo_terminado

func pantalla_final() -> void:
	padre.puede_moverse = false
	padre.velocity = Vector2.ZERO

	crear_pantalla()
	telon.color.a = 0.0

	var fundido = create_tween()
	fundido.tween_property(telon, "color:a", 1.0, 3.0)
	await fundido.finished

	await get_tree().create_timer(1.0).timeout

	# Reflexión final
	texto.add_theme_font_size_override("font_size", 28)
	texto.text = "No podemos cambiar el pasado,\npero sí lo que hacemos con nuestro futuro."

	var reflexion = create_tween()
	reflexion.tween_property(texto, "modulate:a", 1.0, 1.5)
	reflexion.tween_interval(4.0)
	reflexion.tween_property(texto, "modulate:a", 0.0, 1.5)

	await reflexion.finished

	# Título del videojuego
	texto.text = "M E M O R I A S\n\nF I N"
	texto.add_theme_font_size_override("font_size", 48)
	texto.add_theme_color_override(
		"font_color", Color("#e2d4b5")
	)

	var titulo = create_tween()
	titulo.tween_property(texto, "modulate:a", 1.0, 2.0)
	titulo.tween_interval(4.0)
	titulo.tween_property(texto, "modulate:a", 0.0, 2.0)

	await titulo.finished

	# Créditos
	texto.add_theme_font_size_override("font_size", 28)
	texto.add_theme_color_override("font_color", Color.WHITE)

	texto.text = "MEMORIAS\n\nDesarrollado por\nEquipo PyWeekend\n\nGracias por jugar."

	var creditos = create_tween()
	creditos.tween_property(texto, "modulate:a", 1.0, 2.0)

	await creditos.finished

	await get_tree().create_timer(5.0).timeout

	texto.text += "\n\nPresiona ENTER para salir."

	while not Input.is_physical_key_pressed(KEY_ENTER):
		await get_tree().process_frame

	get_tree().quit()
