extends Area2D

var jugador_cerca := false
var inspeccionando := false
var pausa_anterior := false
var animacion: Tween

@onready var aviso: Label = $TextoLibro
@onready var pantalla: Control = $VistaLibro/Pantalla
@onready var sombra: ColorRect = $VistaLibro/Pantalla/Sombra
@onready var libro_grande: TextureRect = $VistaLibro/Pantalla/Centro/LibroGrande


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	aviso.hide()
	pantalla.hide()
	
	# Asegura que la sombra sea opaca y negra al inicio (transparente al 0%)
	sombra.color = Color.BLACK
	sombra.color.a = 0.0
	
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("jugador"):
		return
	jugador_cerca = true
	if not inspeccionando:
		aviso.show()


func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("jugador"):
		return
	jugador_cerca = false
	aviso.hide()


func _process(_delta: float) -> void:
	if inspeccionando:
		if Input.is_action_just_pressed("interactuar") \
				or Input.is_action_just_pressed("ui_cancel"):
			cerrar_libro()
	elif jugador_cerca and Input.is_action_just_pressed("interactuar"):
		abrir_libro()


func abrir_libro() -> void:
	if libro_grande.texture == null:
		push_error("Asigna una imagen a LibroGrande > Texture.")
		return

	inspeccionando = true
	aviso.hide()
	pantalla.show()
	
	# Fuerza el tamaño de pantalla completa por si el Layout no funcionó
	pantalla.set_anchors_preset(Control.PRESET_FULL_RECT)
	sombra.set_anchors_preset(Control.PRESET_FULL_RECT)
	
	# Estado inicial: libro pequeño e invisible, sombra transparente
	libro_grande.pivot_offset = libro_grande.size / 2.0
	libro_grande.scale = Vector2(0.1, 0.1)
	libro_grande.modulate.a = 0.0
	sombra.color.a = 0.0

	pausa_anterior = get_tree().paused
	get_tree().paused = true

	animacion = create_tween().set_parallel(true)
	
	# Animar sombra (opacidad de 0 a 0.7) y zoom del libro simultáneamente
	animacion.tween_property(sombra, "color:a", 0.7, 0.3)
	animacion.tween_property(libro_grande, "modulate:a", 1.0, 0.25)
	animacion.tween_property(
		libro_grande, "scale", Vector2.ONE, 0.35
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func cerrar_libro() -> void:
	if animacion != null and animacion.is_running():
		animacion.kill()

	pantalla.hide()
	inspeccionando = false
	get_tree().paused = pausa_anterior

	if jugador_cerca:
		aviso.show()


func _exit_tree() -> void:
	if inspeccionando:
		get_tree().paused = pausa_anterior
