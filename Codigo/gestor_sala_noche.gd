extends Node2D

# Estados del progreso en la Sala de Noche:
# 0 = Debe llamar a los padres | 1 = Debe mirar el reloj | 2 = Listo para salir a la escuela
var paso_actual: int = 0

func avanzar_paso(nuevo_paso: int, nueva_tarea: String) -> void:
	paso_actual = nuevo_paso
	var hud = find_child("HUD", true, false)
	if hud:
		hud.visible = true
		var tarea = hud.find_child("Tarea", true, false)
		if tarea:
			tarea.text = nueva_tarea
