extends Node2D

var paso_actual: int = 0

func _ready() -> void:
	InventarioGlobal.show()
	# Recupera el paso guardado si el jugador ya había avanzado antes
	if has_node("/root/Global"):
		paso_actual = get_node("/root/Global").paso_sala_noche
	
	# Muestra la tarea correspondiente según su progreso real
	match paso_actual:
		0:
			actualizar_hud("Busca la nota con los teléfonos.")
		1:
			actualizar_hud("Llama a los padres de Camila y Mateo.")
		2:
			actualizar_hud("Revisa la hora en el reloj.")
		_:
			actualizar_hud("Sal rápido hacia la escuela.")

func avanzar_paso(nuevo_paso: int, nueva_tarea: String) -> void:
	paso_actual = nuevo_paso
	if has_node("/root/Global"):
		get_node("/root/Global").paso_sala_noche = nuevo_paso
	actualizar_hud(nueva_tarea)

func actualizar_hud(texto_tarea: String) -> void:
	var hud = find_child("HUD", true, false)
	if hud:
		hud.visible = true
		var tarea = hud.find_child("Tarea", true, false)
		if tarea:
			tarea.text = texto_tarea
		var tarea2 = hud.find_child("Tarea2", true, false)
		if tarea2:
			tarea2.text = ""
