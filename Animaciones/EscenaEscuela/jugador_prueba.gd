extends CharacterBody2D

@export var velocidad: float = 180.0

@onready var sonido_pasos: AudioStreamPlayer = $sonidoPasos


func _ready():
	var pista: AudioStreamMP3

	if get_parent().name == "bosque":
		pista = preload("res://sonidos/PasosBosque.mp3").duplicate()
	else:
		pista = preload("res://sonidos/Pasos.mp3").duplicate()

	pista.loop = true
	sonido_pasos.stream = pista


func _physics_process(_delta):
	var direccion := Vector2.ZERO

	if Input.is_physical_key_pressed(KEY_A):
		direccion.x -= 1
	if Input.is_physical_key_pressed(KEY_D):
		direccion.x += 1
	if Input.is_physical_key_pressed(KEY_W):
		direccion.y -= 1
	if Input.is_physical_key_pressed(KEY_S):
		direccion.y += 1

	direccion = direccion.normalized()

	velocity = direccion * velocidad
	move_and_slide()


func _process(_delta):
	var caminando = (
		is_physics_processing()
		and get_real_velocity().length() > 10.0
	)

	if caminando:
		if not sonido_pasos.playing:
			sonido_pasos.play()
	else:
		if sonido_pasos.playing:
			sonido_pasos.stop()
