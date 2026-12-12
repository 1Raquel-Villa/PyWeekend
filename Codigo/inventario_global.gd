extends CanvasLayer

signal objeto_botado(datos_objeto: Dictionary)

const MAX_OBJETOS: int = 3
# Cada objeto es un Dictionary: {"nombre": "...", "icono": Texture2D, "descripcion": "..."}
var objetos: Array[Dictionary] = []

var panel_inventario: HBoxContainer
var botones_ranura: Array[Button] = []
var iconos: Array[TextureRect] = []

# Ventana de confirmación para botar un objeto
var panel_confirmacion: Panel
var texto_confirmacion: Label
var indice_a_botar: int = -1

# Visor flotante para leer la nota de números cuando quieras (tecla I)
var visor_nota: Control
var imagen_nota_grande: TextureRect
var texto_nota: Label

func _ready() -> void:
	layer = 8
	construir_interfaz()

func construir_interfaz() -> void:
	# Barra inferior derecha con 3 ranuras clicables
	panel_inventario = HBoxContainer.new()
	panel_inventario.position = Vector2(880, 550)
	panel_inventario.add_theme_constant_override("separation", 10)
	add_child(panel_inventario)
	
	for i in range(MAX_OBJETOS):
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(72, 72)
		btn.focus_mode = Control.FOCUS_NONE
		btn.tooltip_text = "Clic para botar objeto"
		# Conecta el clic de esta casilla (0, 1 o 2)
		btn.pressed.connect(_on_ranura_presionada.bind(i))
		panel_inventario.add_child(btn)
		botones_ranura.append(btn)
		
		var tex := TextureRect.new()
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tex.set_anchors_preset(Control.PRESET_FULL_RECT)
		tex.offset_left = 6
		tex.offset_top = 6
		tex.offset_right = -6
		tex.offset_bottom = -6
		tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(tex)
		iconos.append(tex)
	
	# Cuadro pequeño de confirmación encima del inventario
	panel_confirmacion = Panel.new()
	panel_confirmacion.position = Vector2(810, 440)
	panel_confirmacion.size = Vector2(310, 95)
	panel_confirmacion.visible = false
	add_child(panel_confirmacion)
	
	texto_confirmacion = Label.new()
	texto_confirmacion.position = Vector2(12, 10)
	texto_confirmacion.size = Vector2(286, 35)
	texto_confirmacion.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel_confirmacion.add_child(texto_confirmacion)
	
	var btn_si := Button.new()
	btn_si.text = "Sí, botar"
	btn_si.position = Vector2(30, 50)
	btn_si.size = Vector2(110, 32)
	btn_si.pressed.connect(confirmar_botar)
	panel_confirmacion.add_child(btn_si)
	
	var btn_no := Button.new()
	btn_no.text = "Cancelar"
	btn_no.position = Vector2(170, 50)
	btn_no.size = Vector2(110, 32)
	btn_no.pressed.connect(func(): panel_confirmacion.visible = false)
	panel_confirmacion.add_child(btn_no)
	
	# Visor flotante para leer la nota de números (tecla I)
	visor_nota = Control.new()
	visor_nota.visible = false
	add_child(visor_nota)
	
	var fondo := ColorRect.new()
	fondo.color = Color(0, 0, 0, 0.75)
	fondo.size = Vector2(1152, 648)
	visor_nota.add_child(fondo)
	
	imagen_nota_grande = TextureRect.new()
	imagen_nota_grande.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	imagen_nota_grande.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	imagen_nota_grande.position = Vector2(376, 80)
	imagen_nota_grande.size = Vector2(400, 380)
	visor_nota.add_child(imagen_nota_grande)
	
	texto_nota = Label.new()
	texto_nota.position = Vector2(326, 480)
	texto_nota.size = Vector2(500, 100)
	texto_nota.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto_nota.add_theme_font_size_override("font_size", 22)
	visor_nota.add_child(texto_nota)

func agregar_objeto(nombre: String, icono: Texture2D, descripcion: String = "", pensamiento: String = "", retrato: Texture2D = null) -> bool:
	if objetos.size() >= MAX_OBJETOS:
		return false
	objetos.append({
		"nombre": nombre,
		"icono": icono,
		"descripcion": descripcion,
		"pensamiento": pensamiento,
		"retrato": retrato
	})
	actualizar_ranuras()
	return true


func tiene_objeto(nombre: String) -> bool:
	for obj in objetos:
		if obj["nombre"] == nombre:
			return true
	return false

func _on_ranura_presionada(indice: int) -> void:
	# Si la casilla está vacía, no hace nada
	if indice >= objetos.size():
		return
	indice_a_botar = indice
	texto_confirmacion.text = "¿Botar " + objetos[indice]["nombre"] + "?"
	panel_confirmacion.visible = true

func confirmar_botar() -> void:
	if indice_a_botar >= 0 and indice_a_botar < objetos.size():
		var eliminado: Dictionary = objetos[indice_a_botar]
		objetos.remove_at(indice_a_botar)
		actualizar_ranuras()
		objeto_botado.emit(eliminado)
	indice_a_botar = -1
	panel_confirmacion.visible = false

func actualizar_ranuras() -> void:
	for i in range(MAX_OBJETOS):
		if i < objetos.size():
			iconos[i].texture = objetos[i]["icono"]
			botones_ranura[i].tooltip_text = objetos[i]["nombre"] + " (Clic para botar)"
		else:
			iconos[i].texture = null
			botones_ranura[i].tooltip_text = "Vacío"

# Presiona I para mirar la nota guardada en cualquier momento
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_I:
		if visor_nota.visible:
			visor_nota.visible = false
			return
		
		# Revisa si tiene el Libro de La Tunda o la Nota de Teléfonos para mostrarlos en grande
		for obj in objetos:
			if obj["nombre"] == "Libro de La Tunda":
				imagen_nota_grande.texture = obj["icono"]
				texto_nota.text = "Libro: Leyendas del Ecuador (La Tunda)\n[Presiona I para cerrar]"
				visor_nota.visible = true
				return
			elif obj["nombre"] == "Nota de Teléfonos":
				imagen_nota_grande.texture = obj["icono"]
				texto_nota.text = obj["descripcion"] + "\n[Presiona I para cerrar]"
				visor_nota.visible = true
				return
