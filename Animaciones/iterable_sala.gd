extends Area2D

@onready var interfaz_foto: CanvasLayer = $InterfazFoto
@onready var cartel_observar: Label = $CartelObservar
@onready var fondo_oscuro: ColorRect = $InterfazFoto/FondoOscuro
@onready var imagen_foto: TextureRect = $InterfazFoto/TextureRect

# Ajusta este número si quieres el portarretrato aún más grande (ej. 1.5, 2.0, 2.5)
@export var escala_grande: float = 2.0

var jugador_cerca: bool = false
var viendo_foto: bool = false
var jugador_ref: CharacterBody2D = null
var zoom_camara_original: Vector2 = Vector2.ONE

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	interfaz_foto.visible = false
	cartel_observar.visible = false
	
	# Mantiene los píxeles nítidos al agrandar el dibujo
	imagen_foto.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Centra el punto de pivote automáticamente
	imagen_foto.pivot_offset = imagen_foto.size / 2.0

func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		jugador_cerca = true
		jugador_ref = body
		cartel_observar.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		jugador_cerca = false
		if viendo_foto:
			cerrar_foto()
		cartel_observar.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if not jugador_cerca:
		return

	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		if SistemaDe_dialogo.activo:
			return

		get_viewport().set_input_as_handled()

		if viendo_foto:
			cerrar_foto()
		else:
			abrir_foto()


func abrir_foto() -> void:
	viendo_foto = true
	interfaz_foto.visible = true
	cartel_observar.visible = false
	
	# Asegura que el portarretrato quede por encima del fondo negro y centrado en pantalla
	fondo_oscuro.z_index = 0
	imagen_foto.z_index = 1
	var tamano_pantalla := get_viewport().get_visible_rect().size
	imagen_foto.position = (tamano_pantalla / 2.0) - (imagen_foto.size / 2.0) - Vector2(0, 40)
	
	# Empieza transparente y pequeño, y crece hasta 'escala_grande'
	fondo_oscuro.modulate.a = 0.0
	imagen_foto.modulate.a = 0.0
	imagen_foto.scale = Vector2(0.5, 0.5)
	
	var tween := create_tween().set_parallel(true)
	tween.tween_property(fondo_oscuro, "modulate:a", 1.0, 0.25)
	tween.tween_property(imagen_foto, "modulate:a", 1.0, 0.25)
	tween.tween_property(imagen_foto, "scale", Vector2(escala_grande, escala_grande), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	if jugador_ref:
		jugador_ref.puede_moverse = false
		var camara: Camera2D = jugador_ref.find_child("Camera2D", true, false)
		if camara:
			zoom_camara_original = camara.zoom
			tween.tween_property(camara, "zoom", zoom_camara_original * 1.15, 0.3)

func cerrar_foto() -> void:
	viendo_foto = false
	interfaz_foto.visible = false
	if jugador_cerca:
		cartel_observar.visible = true
		
	if jugador_ref:
		jugador_ref.puede_moverse = true
		var camara: Camera2D = jugador_ref.find_child("Camera2D", true, false)
		if camara:
			var tween := create_tween()
			tween.tween_property(camara, "zoom", zoom_camara_original, 0.2)
