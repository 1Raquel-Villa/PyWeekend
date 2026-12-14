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
	var retrato_jose = preload("res://RetratosUnificados/jose/normal_2.png")

	SistemaDe_dialogo.iniciar_dialogo([
		{"nombre": "José", "texto": "¡Papá! Ya me tengo que ir.", "lado": "der", "retrato": retrato_jose},
		{"nombre": "Papá", "texto": "Espera, hijo. ¿No olvidas algo?", "lado": "izq", "retrato": retrato_padre},
		{"nombre": "José", "texto": "¿Mi mochila?", "lado": "der", "retrato": retrato_jose},
		{"nombre": "Papá", "texto": "No. Decirte que te quiero.", "lado": "izq", "retrato": retrato_padre},
		{"nombre": "José", "texto": "¡Yo también te quiero, papá!", "lado": "der", "retrato": retrato_jose},
		{"nombre": "Papá", "texto": "Cuídate mucho. Estaré aquí cuando regreses.", "lado": "izq", "retrato": retrato_padre},
		{"nombre": "José", "texto": "¡Hasta luego!", "lado": "der", "retrato": retrato_jose}
	])

	await SistemaDe_dialogo.dialogo_terminado

	var animacion_jose = jose.get_node("Movimiento_Ninuo")

	var puntos = [
		Vector2(275, 470),
		Vector2(-140, 470),
		$SalidaJose.global_position
	]

	var animaciones = [
		"Movimiento Abajo",
		"Movimiento Izquierda",
		"Movimiento Abajo"
	]

	for i in range(puntos.size()):
		animacion_jose.play(animaciones[i])

		var duracion = jose.global_position.distance_to(puntos[i]) / 180.0

		var caminar = create_tween()
		caminar.tween_property(
			jose, "global_position", puntos[i], duracion
		)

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
	texto.text = "DEVORADORA DE\nMEMORIAS\n\nF I N"
	texto.add_theme_font_size_override("font_size", 48)
	texto.add_theme_color_override(
		"font_color", Color("#e2d4b5")
	)

	var titulo = create_tween()
	titulo.tween_property(texto, "modulate:a", 1.0, 2.0)
	titulo.tween_interval(4.0)
	titulo.tween_property(texto, "modulate:a", 0.0, 2.0)

	await titulo.finished

	
	
	# Creditos generales
	texto.add_theme_font_size_override("font_size", 24)
	texto.add_theme_color_override("font_color", Color("#e2d4b5"))

	texto.text = "DEVORADORA DE MEMORIAS\n\nPROGRAMACIÓN Y DESARROLLO\nAristega Rivera Anahy\nVillafuerte Soriano Raquel Jireth\nCrespín Alava Joel Andrés\nVivar Guerrero Nicolas Luis\n\nARTE E ILUSTRACIÓN\nAristega Rivera Anahy\n\nESPOL - PyWeekend 19.ª edición\nInspirado en la leyenda de La Tunda\nEsmeraldas, Ecuador"

	var creditos = create_tween()
	creditos.tween_property(texto, "modulate:a", 1.0, 2.0)
	creditos.tween_interval(12.0)
	creditos.tween_property(texto, "modulate:a", 0.0, 2.0)

	await creditos.finished


	# Creditos musicales
	texto.add_theme_font_size_override("font_size", 24)
	texto.add_theme_color_override("font_color", Color.WHITE)

	texto.text = "BANDA SONORA\n\nKevin MacLeod\n\nEvening Fall (Piano)\nCheery Monday\nHalf Mystery\nDarkest Child\nChase Pulse Faster\nEvening\n\nFuente: incompetech.com\nLicencia: CC BY 4.0\ncreativecommons.org/licenses/by/4.0/\nAjustes de volumen y reproducción"

	var creditos_musica = create_tween()
	creditos_musica.tween_property(texto, "modulate:a", 1.0, 2.0)
	creditos_musica.tween_interval(12.0)
	creditos_musica.tween_property(texto, "modulate:a", 0.0, 2.0)

	await creditos_musica.finished

	# Agradecimiento final
	texto.add_theme_font_size_override("font_size", 32)
	texto.add_theme_color_override("font_color", Color("#e2d4b5"))
	texto.text = "Gracias por jugar.\n\nPresiona ENTER para salir."

	var agradecimiento = create_tween()
	agradecimiento.tween_property(texto, "modulate:a", 1.0, 2.0)

	await agradecimiento.finished

	while not Input.is_physical_key_pressed(KEY_ENTER):
		await get_tree().process_frame

	get_tree().quit()
