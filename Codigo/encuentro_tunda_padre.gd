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
	
	var sistema = get_node_or_null("/root/SistemaDe_dialogo")
	if sistema:
		sistema.iniciar_dialogo([
			{"nombre": "Papá", "texto": "¿Q-qué...? No puede ser... ¿Elena? ¿Qué estoy viendo?", "lado": "izq", "retrato": retrato_padre_sorprendido},
			{"nombre": "Esposa (?)", "texto": "Jajaja... ¿Sorprendido de verme?", "lado": "der", "retrato": retrato_esposa_burla}
		], jugador)
		await sistema.dialogo_terminado
	
	# Deja correr al Padre por primera vez
	fase = 1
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
	
	var sistema = get_node_or_null("/root/SistemaDe_dialogo")
	if sistema:
		sistema.iniciar_dialogo([
			{"nombre": "Esposa (?)", "texto": "¿Por qué te alejas? ¿No te gusta verme? Oh, es verdad, te asusta ver a tu esposa muerta de nuevo.", "lado": "der", "retrato": retrato_esposa_burla},
			{"nombre": "Papá", "texto": "¡Tú no eres ella! ¡Aléjate de mí!", "lado": "izq", "retrato": retrato_padre_asustado}
		], jugador)
		await sistema.dialogo_terminado
	
	# Deja correr al Padre por segunda vez
	fase = 2
	posicion_inicio_huida = jugador.global_position
	procesando_evento = false

func tercer_corte_y_empuje() -> void:
	procesando_evento = true
	fase = 3
	aparecer_frente_al_jugador()
	
	var sistema = get_node_or_null("/root/SistemaDe_dialogo")
	if sistema:
		sistema.iniciar_dialogo([
			{"nombre": "Esposa (?)", "texto": "Oh vamos, no corriste así cuando descubrí que me fuiste infiel.", "lado": "der", "retrato": retrato_esposa_seria}
		], jugador)
		await sistema.dialogo_terminado
	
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
			{"nombre": "Papá", "texto": "No... no puedo desmayarme...", "lado": "izq", "retrato": retrato_padre_asustado}
		], jugador)
		await sistema.dialogo_terminado
	
	desmayar_y_cambiar_escena()

func desmayar_y_cambiar_escena() -> void:
	var capa := CanvasLayer.new()
	capa.layer = 20
	var telon := ColorRect.new()
	telon.color = Color(0, 0, 0, 0)
	telon.size = Vector2(1152, 648)
	capa.add_child(telon)
	get_tree().root.add_child(capa)
	
	var tween := create_tween()
	tween.tween_property(telon, "color:a", 1.0, 1.2)
	await tween.finished
	await get_tree().create_timer(1.0).timeout
	
	if escena_5_despertar != "":
		get_tree().change_scene_to_file(escena_5_despertar)
	capa.queue_free()

func reproducir_efecto(stream: AudioStream) -> void:
	if stream == null:
		return
	var audio := AudioStreamPlayer.new()
	audio.stream = stream
	add_child(audio)
	audio.play()
	audio.finished.connect(audio.queue_free)

func busqueda_sin_resultado() -> void:
	SistemaDe_dialogo.iniciar_dialogo([
		{"nombre": "Papá", "texto": "¡José! ¡José!", "lado": "ninguno"},
		{"nombre": "Papá", "texto": "¿Dónde estás, hijo?", "lado": "ninguno"},
		{"nombre": "Papá", "texto": "He buscado por todas partes... No encuentro a nadie.", "lado": "ninguno"},
		{"nombre": "Papá", "texto": "Esto no puede ser una simple desaparición.", "lado": "ninguno"},
		{"nombre": "Papá", "texto": "Tal vez alguien del pueblo sepa algo sobre los niños desaparecidos.", "lado": "ninguno"}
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
