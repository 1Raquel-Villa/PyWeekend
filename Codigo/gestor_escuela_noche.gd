extends Node2D

@onready var hud = $HUD
@onready var porton = $PortonCandado


func _ready() -> void:
	InventarioGlobal.show()
	InventarioGlobal.retirar_objeto("Nota de Teléfonos")
	actualizar_objetivos()


func tiene_pistas() -> bool:
	return (
		InventarioGlobal.tiene_objeto("Zapato de Mateo")
		and InventarioGlobal.tiene_objeto("Bincha de Camila")
	)


func puede_entrar_bosque() -> bool:
	return porton.porton_abierto and tiene_pistas()


func actualizar_objetivos() -> void:
	var tiene_zapato = InventarioGlobal.tiene_objeto("Zapato de Mateo")
	var tiene_bincha = InventarioGlobal.tiene_objeto("Bincha de Camila")
	var tiene_llave = InventarioGlobal.tiene_objeto("Llave de la Escuela")

	if not porton.porton_abierto:
		if tiene_llave:
			hud.actualizar_objetivo("Abre el candado del portón.")
		else:
			hud.actualizar_objetivo("Encuentra una forma de entrar.")
		return

	if tiene_zapato and tiene_bincha:
		hud.actualizar_objetivo("Entra al bosque.")

	elif tiene_zapato or tiene_bincha:
		hud.actualizar_objetivo("Encuentra la pista restante.")

	else:
		hud.actualizar_objetivo("Busca pistas de los niños.")
