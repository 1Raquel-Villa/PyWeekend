extends Node2D

@export_group("Fondos de la Sala")
@export var fondo_sala_normal: Texture2D
@export var fondo_muebles_movidos: Texture2D
@export var fondo_ritual_encendido: Texture2D

@export_group("Minijuego y Retratos")
@export var imagen_piezas_rompecabezas: Texture2D
@export var retrato_padre_normal: Texture2D
@export var retrato_padre_frustrado: Texture2D
@export var retrato_abuelo_serio: Texture2D

@export_group("Sonidos Opcionales")
@export var sonido_rezos: AudioStream

@onready var sprite_fondo: Sprite2D = $CasaCultonoche
@onready var padre: CharacterBody2D = find_child("Padre", true, false)
@onready var abuelo: Node2D = find_child("Abuelo", true, false)

var ritual_terminado: bool = false
var zona_ritual: Area2D
var cartel_ritual: Label
var capa_telon: CanvasLayer = null
var telon: ColorRect = null

func _ready() -> void:
	# 1. Pone el fondo inicial (sala normal)
	if sprite_fondo and fondo_sala_normal:
		sprite_fondo.texture = fondo_sala_normal
	
	# 2. Hace que el Abuelo mire hacia el frente ("Abuelo-Frente")
	if abuelo:
		var anim_abuelo: AnimatedSprite2D = abuelo.find_child("AnimatedSprite2D", true, false)
		if anim_abuelo and anim_abuelo.sprite_frames and anim_abuelo.sprite_frames.has_animation("Abuelo-Frente"):
			anim_abuelo.play("Abuelo-Frente")
	
	# 3. Oculta las velas encendidas al inicio
	establecer_velas_visibles(false)
	
	iniciar_secuencia_llegada()

func establecer_velas_visibles(estado: bool) -> void:
	for nodo in find_children("Vela*", "Node2D", true, false):
		nodo.visible = estado

func iniciar_secuencia_llegada() -> void:
	actualizar_mision("Libera espacio")
	await get_tree().create_timer(0.8).timeout
	
	var sistema = get_node_or_null("/root/SistemaDe_dialogo")
	if sistema:
		sistema.iniciar_dialogo([
			{"nombre": "Papá", "texto": "Voy a hacer espacio.", "lado": "izq", "retrato": retrato_padre_normal}
		], padre)
		await sistema.dialogo_terminado
	
	# Fundido a negro para mover los muebles
	await fundido_negro(true, 0.8)
	if sprite_fondo and fondo_muebles_movidos:
		sprite_fondo.texture = fondo_muebles_movidos
	await get_tree().create_timer(0.6).timeout
	await fundido_negro(false, 0.8)
	
	# Habilita el centro del círculo para iniciar el minijuego del ritual
	actualizar_mision("Realiza el ritual")
	crear_zona_ritual()

var jugador_en_centro: bool = false
var minijuego_abierto: bool = false

func crear_zona_ritual() -> void:
	zona_ritual = Area2D.new()
	zona_ritual.global_position = Vector2(0, 0)
	
	var col := CollisionShape2D.new()
	var forma := CircleShape2D.new()
	forma.radius = 90.0
	col.shape = forma
	zona_ritual.add_child(col)
	
	cartel_ritual = Label.new()
	cartel_ritual.text = "[E] Realizar ritual"
	cartel_ritual.position = Vector2(-55, -65)
	cartel_ritual.visible = false
	zona_ritual.add_child(cartel_ritual)
	
	add_child(zona_ritual)
	
	zona_ritual.body_entered.connect(func(b):
		if b is CharacterBody2D and b != abuelo and not minijuego_abierto:
			jugador_en_centro = true
			cartel_ritual.visible = true
	)
	zona_ritual.body_exited.connect(func(b):
		if b is CharacterBody2D and b != abuelo:
			jugador_en_centro = false
			cartel_ritual.visible = false
	)

func _process(_delta: float) -> void:
	if jugador_en_centro and not minijuego_abierto and not ritual_terminado:
		if Input.is_action_just_pressed("interactuar") or Input.is_key_pressed(KEY_E):
			abrir_minijuego_ritual()

func abrir_minijuego_ritual() -> void:
	minijuego_abierto = true
	if cartel_ritual:
		cartel_ritual.visible = false
	if zona_ritual:
		zona_ritual.queue_free()
	if padre and "puede_moverse" in padre:
		padre.puede_moverse = false
	
	# Crea directamente el CanvasLayer con minijuego_virtual.gd (sin depender de rutas .tscn)
	var script_mj := load("res://minijuego_virtual.gd")
	var mj := CanvasLayer.new()
	mj.layer = 15
	mj.follow_viewport_enabled = false
	mj.set_script(script_mj)
	add_child(mj)
	mj.iniciar_con_imagen(imagen_piezas_rompecabezas)
	
	await mj.ritual_completado
	
	# Transición al círculo mágico iluminado + velas encendidas
	await fundido_negro(true, 0.7)
	if sprite_fondo and fondo_ritual_encendido:
		sprite_fondo.texture = fondo_ritual_encendido
	establecer_velas_visibles(true)
	await get_tree().create_timer(0.5).timeout
	await fundido_negro(false, 0.7)
	
	# Rezos del Abuelo y frustración del Padre
	reproducir_rezos()
	var sistema = get_node_or_null("/root/SistemaDe_dialogo")
	if sistema:
		sistema.iniciar_dialogo([
			{"nombre": "Anciano", "texto": "Por las aguas del manglar y la luz de estas velas, que el hechizo sea quebrantado...", "lado": "der", "retrato": retrato_abuelo_serio},
			{"nombre": "Papá", "texto": "¿Ya terminó?", "lado": "izq", "retrato": retrato_padre_normal},
			{"nombre": "Anciano", "texto": "Sí, hijo. El rezo está hecho.", "lado": "der", "retrato": retrato_abuelo_serio},
			{"nombre": "Papá", "texto": "No parece que haya funcionado... ¡No siento que haya cambiado nada! Mejor volveré al bosque a buscar a mi hijo yo mismo.", "lado": "izq", "retrato": retrato_padre_frustrado}
		], padre)
		await sistema.dialogo_terminado
	
	ritual_terminado = true
	Global.ritual_completado = true

	$ZonaSalida.monitoring = true

	if padre and "puede_moverse" in padre:
		padre.puede_moverse = true

	actualizar_mision("Regresa al bosque a buscar a tu hijo.")


func reproducir_rezos() -> void:
	if sonido_rezos == null:
		return

	var audio := AudioStreamPlayer.new()
	audio.stream = sonido_rezos
	audio.volume_db = -22.0
	add_child(audio)
	audio.play()

	await get_tree().create_timer(3.0).timeout

	var salida := create_tween()
	salida.tween_property(audio, "volume_db", -60.0, 1.0)
	await salida.finished

	audio.stop()
	audio.queue_free()

func actualizar_mision(texto: String) -> void:
	var hud = get_node_or_null("Objetivos")

	if hud:
		hud.actualizar_objetivo(texto)

func fundido_negro(oscurecer: bool, duracion: float) -> void:
	if capa_telon == null:
		capa_telon = CanvasLayer.new()
		capa_telon.layer = 15
		telon = ColorRect.new()
		telon.color = Color(0, 0, 0, 0)
		telon.size = Vector2(1152, 648)
		capa_telon.add_child(telon)
		add_child(capa_telon)
	
	var destino_alpha := 1.0 if oscurecer else 0.0
	var tween := create_tween()
	tween.tween_property(telon, "color:a", destino_alpha, duracion)
	await tween.finished
