extends CanvasLayer

signal dialogo_terminado

@onready var fondo_oscuro: ColorRect = $FondoOscuro
@onready var retrato_izq: TextureRect = $RetratoIzquierda
@onready var retrato_der: TextureRect = $RetratoDerecha
@onready var caja_texto: Panel = $CajaTexto
@onready var nombre_label: Label = $CajaTexto/NombrePersonaje
@onready var texto_label: RichTextLabel = $CajaTexto/TextoDialogo

var lineas_actuales: Array = []
var indice_linea: int = 0
var activo: bool = false
var escribiendo: bool = false
var tween_texto: Tween
var jugador_ref: Node2D = null

func _ready() -> void:
	visible = false
	acomodar_interfaz()

func acomodar_interfaz() -> void:
	# Asegura que el fondo cubra toda la pantalla (1152x648)
	fondo_oscuro.position = Vector2.ZERO
	fondo_oscuro.size = Vector2(1152, 648)
	
	# Configura Retrato Izquierdo (Ninuo)
	retrato_izq.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	retrato_izq.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	retrato_izq.position = Vector2(60, 120)
	retrato_izq.size = Vector2(360, 380)
	retrato_izq.pivot_offset = retrato_izq.size / 2.0
	
	# Configura Retrato Derecho (Papá / NPC)
	retrato_der.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	retrato_der.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	retrato_der.position = Vector2(732, 120)
	retrato_der.size = Vector2(360, 380)
	retrato_der.pivot_offset = retrato_der.size / 2.0
	
	# Configura la Caja de Texto en la parte inferior
	caja_texto.position = Vector2(56, 460)
	caja_texto.size = Vector2(1040, 160)
	
	# Nombre del personaje arriba a la izquierda dentro de la caja
	nombre_label.position = Vector2(24, 14)
	nombre_label.size = Vector2(400, 35)
	nombre_label.add_theme_font_size_override("font_size", 24)
	
	# Texto del diálogo debajo del nombre
	texto_label.position = Vector2(24, 52)
	texto_label.size = Vector2(990, 95)
	texto_label.add_theme_font_size_override("normal_font_size", 20)

# Función principal que llamarás desde cualquier NPC o evento
func iniciar_dialogo(lineas: Array, jugador: Node2D = null) -> void:
	if lineas.is_empty():
		return
	
	lineas_actuales = lineas
	indice_linea = 0
	activo = true
	jugador_ref = jugador
	
	# Congela al jugador mientras conversa
	if jugador_ref and "puede_moverse" in jugador_ref:
		jugador_ref.puede_moverse = false
	
	visible = true
	retrato_izq.texture = null
	retrato_der.texture = null
	
	# Efecto de aparición del fondo oscuro
	fondo_oscuro.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(fondo_oscuro, "modulate:a", 1.0, 0.2)
	
	mostrar_linea()

func mostrar_linea() -> void:
	var datos: Dictionary = lineas_actuales[indice_linea]
	
	nombre_label.text = datos.get("nombre", "")
	texto_label.text = datos.get("texto", "")
	var lado: String = datos.get("lado", "ninguno") # "izq", "der" o "ninguno"
	var imagen: Texture2D = datos.get("retrato", null)
	
	# Actualiza retrato y resalta al que habla (estilo Dead Plate)
	if lado == "izq":
		if imagen != null:
			retrato_izq.texture = imagen
		resaltar_personaje(retrato_izq, true)
		resaltar_personaje(retrato_der, false)
	elif lado == "der":
		if imagen != null:
			retrato_der.texture = imagen
		resaltar_personaje(retrato_der, true)
		resaltar_personaje(retrato_izq, false)
	else:
		resaltar_personaje(retrato_izq, false)
		resaltar_personaje(retrato_der, false)
	
	# Efecto máquina de escribir (letra por letra)
	texto_label.visible_ratio = 0.0
	escribiendo = true
	if tween_texto:
		tween_texto.kill()
	
	var duracion: float = texto_label.text.length() * 0.03
	tween_texto = create_tween()
	tween_texto.tween_property(texto_label, "visible_ratio", 1.0, duracion)
	tween_texto.finished.connect(func(): escribiendo = false)

func resaltar_personaje(retrato: TextureRect, hablando: bool) -> void:
	if retrato.texture == null:
		return
	var tween := create_tween().set_parallel(true)
	if hablando:
		# Se ilumina y sube ligeramente
		tween.tween_property(retrato, "modulate", Color(1, 1, 1, 1), 0.15)
		tween.tween_property(retrato, "scale", Vector2(1.03, 1.03), 0.15)
	else:
		# Se oscurece un poco mientras escucha
		tween.tween_property(retrato, "modulate", Color(0.45, 0.45, 0.45, 0.9), 0.15)
		tween.tween_property(retrato, "scale", Vector2(0.97, 0.97), 0.15)

func _input(event: InputEvent) -> void:
	if not activo:
		return
	
	# Avanza el diálogo con Espacio, Enter, V o clic izquierdo del mouse
	var avanzar: bool = event.is_action_pressed("ui_accept") \
		or (event is InputEventKey and event.pressed and event.keycode == KEY_F and not event.echo) \
		or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
	
	if avanzar:
		get_viewport().set_input_as_handled()
		if escribiendo:
			# Si aún está escribiendo, completa la frase al instante
			tween_texto.kill()
			texto_label.visible_ratio = 1.0
			escribiendo = false
		else:
			indice_linea += 1
			if indice_linea < lineas_actuales.size():
				mostrar_linea()
			else:
				cerrar_dialogo()

func cerrar_dialogo() -> void:
	activo = false
	visible = false
	if jugador_ref and "puede_moverse" in jugador_ref:
		jugador_ref.puede_moverse = true
	dialogo_terminado.emit()
