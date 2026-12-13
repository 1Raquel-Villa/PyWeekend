extends CanvasLayer

@onready var objetivos: Control = $Objetivos
@onready var tarea_label: Label = $Objetivos/Tarea
@onready var titulo: Label = $Objetivos/Titulo


func _ready() -> void:
	layer = 5
	follow_viewport_enabled = false

	preparar_control(objetivos)
	preparar_control(titulo)
	preparar_control(tarea_label)

	objetivos.position = Vector2(24, 24)
	objetivos.size = Vector2(350, 100)

	var estilo = StyleBoxFlat.new()
	estilo.bg_color = Color(0.04, 0.04, 0.04, 0.85)
	estilo.set_corner_radius_all(6)

	objetivos.add_theme_stylebox_override("panel", estilo)

	titulo.text = "OBJETIVO ACTUAL"
	titulo.position = Vector2(14, 10)
	titulo.size = Vector2(322, 22)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	titulo.add_theme_font_size_override("font_size", 14)
	titulo.add_theme_color_override("font_color", Color("#D8C69D"))

	tarea_label.position = Vector2(14, 34)
	tarea_label.size = Vector2(322, 60)
	tarea_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	tarea_label.add_theme_font_size_override("font_size", 20)
	tarea_label.add_theme_color_override("font_color", Color.WHITE)
	tarea_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var tarea2 = objetivos.get_node_or_null("Tarea2")

	if tarea2:
		tarea2.hide()

	objetivos.show()


func preparar_control(nodo: Control) -> void:
	if "offset_transform_enabled" in nodo:
		nodo.set("offset_transform_enabled", false)

	nodo.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	nodo.scale = Vector2.ONE
	nodo.rotation = 0.0
	nodo.mouse_filter = Control.MOUSE_FILTER_IGNORE

	if nodo is Label:
		nodo.label_settings = null


func actualizar_objetivo(nuevo_objetivo: String) -> void:
	tarea_label.text = nuevo_objetivo
	show()


func ocultar_hud() -> void:
	hide()
