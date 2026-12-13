extends Control

var ventana_opciones: AcceptDialog

func _ready() -> void:
	InventarioGlobal.hide()

	for boton in $Menú.get_children():
		if boton is Button:
			boton.add_theme_color_override("font_hover_color", Color("#D6B778"))
			boton.add_theme_color_override("font_pressed_color", Color("#A88B55"))

	if OS.has_feature("web"):
		$Menú/Salir.hide()

	crear_opciones()


func crear_opciones() -> void:
	ventana_opciones = AcceptDialog.new()
	ventana_opciones.title = "Opciones"
	ventana_opciones.ok_button_text = "Volver"
	add_child(ventana_opciones)

	var contenido = VBoxContainer.new()
	contenido.custom_minimum_size = Vector2(380, 80)
	ventana_opciones.add_child(contenido)

	var texto = Label.new()
	texto.text = "Volumen general"
	contenido.add_child(texto)

	var volumen = HSlider.new()
	volumen.min_value = 0.0
	volumen.max_value = 1.0
	volumen.step = 0.01
	volumen.value = 0.0 if AudioServer.is_bus_mute(0) else db_to_linear(AudioServer.get_bus_volume_db(0))
	contenido.add_child(volumen)

	volumen.value_changed.connect(cambiar_volumen)


func cambiar_volumen(valor: float) -> void:
	AudioServer.set_bus_mute(0, valor == 0.0)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(valor, 0.001)))


func _on_jugar_pressed() -> void:
	InventarioGlobal.hide()
	get_tree().change_scene_to_file("res://Juego.tscn")


func _on_opciones_pressed() -> void:
	ventana_opciones.popup_centered(Vector2i(420, 160))



func _on_salir_pressed() -> void:
	get_tree().quit()
