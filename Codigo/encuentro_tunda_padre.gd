extends Area2D

@export_group("Personajes y Escena 5")
@export var tunda_madre: Node2D
@export_file("*.tscn") var escena_5_despertar: String

@export_group("Retratos Dead Plate")
@export var retrato_padre_sorprendido: Texture2D
@export var retrato_padre_asustado: Texture2D
@export var retrato_esposa_seria: Texture2D
@export var retrato_esposa_burla: Texture2D

@export_group("Sonidos Opcionales")
@export var sonido_risa: AudioStream
@export var sonido_golpe: AudioStream

@onready var jugador: CharacterBody2D = $"../Padre"

# Fases: 0 = Sin iniciar | 1 = Huyendo 1ra vez | 2 = Huyendo 2da vez | 3 = Finalizado
var fase: int = 0
var posicion_inicio_huida: Vector2 = Vector2.ZERO
var distancia_para_cortar_paso: float = 150.0
var procesando_evento: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if tunda_madre:
		tunda_madre.visible = false
	actualizar_objetivo_bosque.call_deferred()

func _on_body_entered(body: Node2D) -> void:
	if body != jugador or fase != 0 or procesando_evento:
		return

	if not Global.ritual_completado:
		procesando_evento = true
		busqueda_sin_resultado.call_deferred()
	else:
		iniciar_primer_encuentro()

func iniciar_primer_encuentro() -> void:
	procesando_evento = true
	if tunda_madre:
		tunda_madre.visible = true
	
	reproducir_efecto(sonido_risa)
	await vibrar_camara(4.0, 0.5)
	var sistema = get_node_or_null("/root/SistemaDe_dialogo")
	if sistema:
		sistema.iniciar_dialogo([
			{"nombre": "Papá", "texto": "¿Elena...? No... No puede ser.", "lado": "izq", "retrato": preload("res://RetratosUnificados/padre/asustado.png")},			{"nombre": "Elena (?)", "texto": "Ha pasado mucho tiempo, ¿verdad?", "lado": "der", "retrato": retrato_esposa_seria},
			{"nombre": "Papá", "texto": "Pero tú... Tú estás muerta.", "lado": "izq", "retrato": retrato_padre_asustado},
			{"nombre": "Elena (?)", "texto": "Dime... ¿Dónde está nuestro hijo?", "lado": "der", "retrato": retrato_esposa_seria},
			{"nombre": "Papá", "texto": "Estoy buscándolo...", "lado": "izq", "retrato": retrato_padre_asustado},
			{"nombre": "Elena (?)", "texto": "Siempre llegas demasiado tarde.", "lado": "der", "retrato": retrato_esposa_burla}
		], jugador)

	
	# Deja correr al Padre por primera vez
	fase = 1
	cambiar_objetivo("Aléjate de ella.")
	posicion_inicio_huida = jugador.global_position
	procesando_evento = false

func _physics_process(_delta: float) -> void:
	if procesando_evento or jugador == null:
		return
	
	# Cuando el Padre intenta huir (corre cierta distancia), La Tunda le corta el paso
	if fase == 1 and jugador.global_position.distance_to(posicion_inicio_huida) >= distancia_para_cortar_paso:
		segundo_corte_de_paso()
	elif fase == 2 and jugador.global_position.distance_to(posicion_inicio_huida) >= distancia_para_cortar_paso:
		tercer_corte_y_empuje()

func aparecer_frente_al_jugador() -> void:
	if tunda_madre == null or jugador == null:
		return
	# Calcula hacia dónde está corriendo el Padre para aparecer justo delante de él
	var dir_huida := jugador.velocity.normalized()
	if dir_huida == Vector2.ZERO:
		dir_huida = Vector2.RIGHT
	tunda_madre.global_position = jugador.global_position + (dir_huida * 65.0)
	tunda_madre.visible = true

func segundo_corte_de_paso() -> void:
	procesando_evento = true
	aparecer_frente_al_jugador()
	reproducir_efecto(sonido_risa)
	await vibrar_camara(8.0, 0.8)
	var sistema = get_node_or_null("/root/SistemaDe_dialogo")
	if sistema:
		sistema.iniciar_dialogo([
			{"nombre": "Elena (?)", "texto": "¿Por qué huyes de mí?", "lado": "der", "retrato": retrato_esposa_burla},
			{"nombre": "Papá", "texto": "¡Tú no eres Elena!", "lado": "izq", "retrato": preload("res://RetratosUnificados/padre/asustado.png")},
			{"nombre": "Elena (?)", "texto": "José solamente quería que le prestaras atención.", "lado": "der", "retrato": retrato_esposa_seria},
			{"nombre": "Elena (?)", "texto": "Pero estabas demasiado ocupado lamentándote por tu propia vida.", "lado": "der", "retrato": retrato_esposa_seria},
			{"nombre": "Papá", "texto": "¡Cállate! ¡No sabes nada de nosotros!", "lado": "izq", "retrato": retrato_padre_asustado},
			{"nombre": "Elena (?)", "texto": "¿Y si él tampoco vuelve a casa?", "lado": "der", "retrato": retrato_esposa_burla},
			{"nombre": "Elena (?)", "texto": "¿Vas a esperar a que sea demasiado tarde otra vez?", "lado": "der", "retrato": retrato_esposa_burla}
		], jugador)

		await sistema.dialogo_terminado
	
	# Deja correr al Padre por segunda vez
	fase = 2
	cambiar_objetivo("¡Huye de ella!")
	posicion_inicio_huida = jugador.global_position
	procesando_evento = false

func tercer_corte_y_empuje() -> void:
	procesando_evento = true
	fase = 3
	cambiar_objetivo("Resiste.")
	aparecer_frente_al_jugador()
	await vibrar_camara(14.0, 1.2)
	var sistema = get_node_or_null("/root/SistemaDe_dialogo")
	if sistema:
		sistema.iniciar_dialogo([
			{"nombre": "Elena (?)", "texto": "¿Recuerdas aquella noche?", "lado": "der", "retrato": retrato_esposa_seria},
			{"nombre": "Papá", "texto": "No... Por favor...", "lado": "izq", "retrato": preload("res://RetratosUnificados/padre/asustado.png")},			{"nombre": "Elena (?)", "texto": "Cuando descubrí que me habías sido infiel.", "lado": "der", "retrato": retrato_esposa_seria},
			{"nombre": "Elena (?)", "texto": "Salí de casa llorando. Nunca volví.", "lado": "der", "retrato": retrato_esposa_seria},
			{"nombre": "Papá", "texto": "¡Fue un accidente! ¡Yo nunca quise que sucediera!", "lado": "izq", "retrato": retrato_padre_asustado},
			{"nombre": "Papá", "texto": "¡Fue un accidente! ¡Yo nunca quise que sucediera!", "lado": "izq", "retrato": preload("res://RetratosUnificados/padre/asustado.png")},
			{"nombre": "Papá", "texto": "¡BASTA! ¡TÚ NO ERES ELLA!", "lado": "izq", "retrato": preload("res://RetratosUnificados/padre/enojado.png")}
		], jugador)

		await sistema.dialogo_terminado
	await mostrar_recuerdos()
	# Empuje físico hacia atrás
	jugador.puede_moverse = false
	reproducir_efecto(sonido_golpe)
	
	var dir_empuje := (jugador.global_position - tunda_madre.global_position).normalized()
	if dir_empuje == Vector2.ZERO:
		dir_empuje = Vector2.LEFT
	
	var tween_empuje := create_tween()
	tween_empuje.tween_property(jugador, "global_position", jugador.global_position + (dir_empuje * 95.0), 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tween_empuje.finished
	
	# Pensamiento antes de desmayarse
	if sistema:
		sistema.iniciar_dialogo([
			{"nombre": "Papá", "texto": "Elena... Perdóname...", "lado": "izq", "retrato": retrato_padre_asustado},
			{"nombre": "Papá", "texto": "José... No puedo perderte también a ti.", "lado": "izq", "retrato": retrato_padre_asustado},
			{"nombre": "Papá", "texto": "Tengo que... encontrarte...", "lado": "izq", "retrato": retrato_padre_asustado}
		], jugador)

		await sistema.dialogo_terminado
	
	desmayar_y_cambiar_escena()

func desmayar_y_cambiar_escena() -> void:
	jugador.puede_moverse = false
	jugador.velocity = Vector2.ZERO

	# El padre pierde el equilibrio
	jugador.set_physics_process(false)

	var sprite_padre = jugador.get_node("AnimatedSprite2D")
	sprite_padre.play("Padre-frente")
	sprite_padre.pause()

	await vibrar_camara(3.0, 0.4)

	var mareo := create_tween()
	mareo.tween_property(sprite_padre, "rotation_degrees", -10.0, 0.35)
	mareo.tween_property(sprite_padre, "rotation_degrees", 15.0, 0.4)
	mareo.tween_property(sprite_padre, "rotation_degrees", -5.0, 0.3)

	await mareo.finished

	# El padre cae inconsciente
	var caida := create_tween()
	caida.tween_property(
		sprite_padre,
		"rotation_degrees",
		75.0,
		0.65
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	await caida.finished

	reproducir_efecto(sonido_golpe)
	await vibrar_camara(6.0, 0.25)
	await get_tree().create_timer(0.8).timeout


	var capa := CanvasLayer.new()
	capa.layer = 30
	add_child(capa)

	var telon := ColorRect.new()
	telon.color = Color(0, 0, 0, 0)
	telon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(telon)
	telon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# El padre comienza a perder la visión
	var tween := create_tween()

	tween.tween_property(telon, "color:a", 0.35, 0.8)
	tween.tween_property(telon, "color:a", 0.15, 0.6)
	tween.tween_property(telon, "color:a", 0.75, 1.2)
	tween.tween_property(telon, "color:a", 0.45, 0.8)
	tween.tween_property(telon, "color:a", 1.0, 2.0)

	await tween.finished
	await get_tree().create_timer(1.5).timeout
	var voz_jose := Label.new()
	voz_jose.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	voz_jose.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	voz_jose.add_theme_font_size_override("font_size", 30)
	voz_jose.add_theme_color_override("font_color", Color.WHITE)
	voz_jose.modulate.a = 0.0

	capa.add_child(voz_jose)
	voz_jose.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Primera voz lejana
	voz_jose.text = "¿Papá...?"

	var voz_1 := create_tween()
	voz_1.tween_property(voz_jose, "modulate:a", 0.55, 1.2)
	voz_1.tween_interval(1.5)
	voz_1.tween_property(voz_jose, "modulate:a", 0.0, 1.0)

	await voz_1.finished
	await get_tree().create_timer(0.8).timeout

	# José grita pidiendo ayuda
	voz_jose.text = "¡Papá! ¡Ayúdame!"
	voz_jose.add_theme_font_size_override("font_size", 40)

	var voz_2 := create_tween()
	voz_2.tween_property(voz_jose, "modulate:a", 1.0, 0.4)
	voz_2.tween_interval(2.0)
	voz_2.tween_property(voz_jose, "modulate:a", 0.0, 1.2)

	await voz_2.finished
	await get_tree().create_timer(0.8).timeout

	# Transición directa a la escena 9
	var error = get_tree().change_scene_to_file("res://escena_9.tscn")

	if error != OK:
		push_error("No se pudo cargar la escena 9.")
		capa.queue_free()
		jugador.puede_moverse = true



func reproducir_efecto(stream: AudioStream) -> void:
	if stream == null:
		return

	var audio := AudioStreamPlayer.new()
	audio.stream = stream
	audio.volume_db = -12.0
	add_child(audio)
	audio.play()
	audio.finished.connect(audio.queue_free)

func busqueda_sin_resultado() -> void:

	SistemaDe_dialogo.iniciar_dialogo([
		{"nombre": "Papá", "texto": "¡José! ¡José!", "lado": "izq", "retrato": preload("res://RetratosUnificados/padre/enojado.png")},
		{"nombre": "Papá", "texto": "¿Dónde estás, hijo?", "lado": "izq", "retrato": preload("res://RetratosUnificados/padre/asustado.png")},
		{"nombre": "Papá", "texto": "He buscado por todas partes... No encuentro a nadie.", "lado": "izq", "retrato": preload("res://RetratosUnificados/padre/triste.png")},
		{"nombre": "Papá", "texto": "Esto no puede ser una simple desaparición.", "lado": "izq", "retrato": preload("res://RetratosUnificados/padre/confundido.png")},
		{"nombre": "Papá", "texto": "Tal vez alguien del pueblo sepa algo sobre los niños desaparecidos.", "lado": "izq", "retrato": preload("res://RetratosUnificados/padre/decidido.png")}
	], jugador)


	await SistemaDe_dialogo.dialogo_terminado

	jugador.puede_moverse = false

	var capa = CanvasLayer.new()
	capa.layer = 20
	add_child(capa)

	var telon = ColorRect.new()
	telon.color = Color(0, 0, 0, 0)
	capa.add_child(telon)
	telon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var texto = Label.new()
	texto.text = "A la mañana siguiente..."
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	texto.add_theme_font_size_override("font_size", 32)
	texto.modulate.a = 0.0
	capa.add_child(texto)
	texto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var tween = create_tween()
	tween.tween_property(telon, "color:a", 1.0, 1.2)
	tween.tween_property(texto, "modulate:a", 1.0, 0.6)
	tween.tween_interval(2.5)
	tween.tween_property(texto, "modulate:a", 0.0, 0.6)

	await tween.finished

	Global.biblioteca_habilitada = true

	var error = get_tree().change_scene_to_file(
		"res://Escena - Biblioteca/Biblioteca.tscn"
	)

	if error != OK:
		Global.biblioteca_habilitada = false
		capa.queue_free()
		jugador.puede_moverse = true
		procesando_evento = false

func actualizar_objetivo_bosque() -> void:
	var hud = get_parent().get_node_or_null("Objetivos")

	if hud:
		if Global.ritual_completado:
			hud.actualizar_objetivo("Continúa buscando a José.")
		else:
			hud.actualizar_objetivo("Busca señales de José.")

func cambiar_objetivo(texto: String) -> void:
	var hud = get_parent().get_node_or_null("Objetivos")

	if hud:
		hud.actualizar_objetivo(texto)
		
		

func mostrar_recuerdos() -> void:
	jugador.puede_moverse = false
	jugador.velocity = Vector2.ZERO

	var capa := CanvasLayer.new()
	capa.layer = 30
	add_child(capa)

	# Musica exclusiva de los recuerdos
	var ambiente = get_node_or_null("/root/MusicaAmbiente") as AudioStreamPlayer
	var musica_recuerdo := AudioStreamPlayer.new()
	var reanudar_ambiente: bool = false
	var ruta_musica = "res://sonidos/musica_triste.mp3"

	capa.add_child(musica_recuerdo)

	if ResourceLoader.exists(ruta_musica):
		musica_recuerdo.stream = load(ruta_musica)

		if ambiente != null and ambiente.playing:
			if not ambiente.stream_paused:
				ambiente.stream_paused = true
				reanudar_ambiente = true

		musica_recuerdo.volume_db = -45.0
		musica_recuerdo.play()

		var entrada_musica := create_tween()
		entrada_musica.tween_property(
			musica_recuerdo, "volume_db", -17.0, 1.5
		)


	# Fondo de la cinematica
	var fondo := ColorRect.new()
	fondo.color = Color.BLACK
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Imagen a pantalla completa
	var imagen := TextureRect.new()
	imagen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	imagen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	imagen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	imagen.modulate.a = 0.0
	capa.add_child(imagen)
	imagen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Subtitulos
	var texto := Label.new()
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	texto.add_theme_font_size_override("font_size", 26)
	texto.add_theme_color_override("font_color", Color.WHITE)
	texto.add_theme_color_override("font_shadow_color", Color.BLACK)
	texto.add_theme_constant_override("shadow_offset_x", 2)
	texto.add_theme_constant_override("shadow_offset_y", 2)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.modulate.a = 0.0

	capa.add_child(texto)
	texto.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	texto.offset_left = 40
	texto.offset_right = -40
	texto.offset_top = -110
	texto.offset_bottom = -30

	# Imagenes de los recuerdos
	var imagenes = [
		preload("res://CinematicaMadre/01.png"),
		preload("res://CinematicaMadre/02.png"),
		preload("res://CinematicaMadre/03.png"),
		preload("res://CinematicaMadre/04.png"),
		preload("res://CinematicaMadre/05.png")
	]

	var frases = [
		"¿Cómo pudiste hacerme esto?",
		"",
		"Todo fue mi culpa...",
		"Debí haberla detenido...",
		"¡No quiero perder a José también!"
	]

	var duraciones = [
		3.5,
		2.5,
		3.0,
		4.0,
		3.0
	]

	# Destello inicial
	fondo.color = Color(0.8, 0.8, 0.8)

	var destello := create_tween()
	destello.tween_property(fondo, "color", Color.BLACK, 0.7)
	await destello.finished

	# Reproducir la cinematica
	for i in range(imagenes.size()):
		imagen.texture = imagenes[i]
		texto.text = frases[i]

		var entrada := create_tween().set_parallel(true)
		entrada.tween_property(imagen, "modulate:a", 1.0, 0.6)
		entrada.tween_property(texto, "modulate:a", 1.0, 0.6)
		await entrada.finished

		await get_tree().create_timer(duraciones[i]).timeout

		var salida := create_tween().set_parallel(true)
		salida.tween_property(imagen, "modulate:a", 0.0, 0.6)
		salida.tween_property(texto, "modulate:a", 0.0, 0.6)
		await salida.finished

	# Regresar al bosque
	var regreso := create_tween()
	regreso.tween_property(fondo, "color:a", 0.0, 1.0)

	if musica_recuerdo.playing:
		regreso.parallel().tween_property(
			musica_recuerdo, "volume_db", -45.0, 1.0
		)

	await regreso.finished

	musica_recuerdo.stop()

	if reanudar_ambiente and is_instance_valid(ambiente):
		ambiente.stream_paused = false

	capa.queue_free()


func vibrar_camara(intensidad: float, duracion: float) -> void:
	var camara := jugador.get_node_or_null("Camera2D") as Camera2D

	if camara == null:
		return

	var posicion_original := camara.offset
	var tiempo := 0.0

	while tiempo < duracion:
		camara.offset = posicion_original + Vector2(
			randf_range(-intensidad, intensidad),
			randf_range(-intensidad, intensidad)
		)

		await get_tree().create_timer(0.04).timeout
		tiempo += 0.04

	camara.offset = posicion_original
