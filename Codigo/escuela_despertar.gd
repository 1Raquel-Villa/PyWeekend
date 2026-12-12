extends Node2D

@export var retrato_padre_aturdido: Texture2D
@export var retrato_padre_decidido: Texture2D
@export_multiline var nueva_mision: String = "Ve al pueblo a buscar ayuda sobre La Tunda."

func _ready() -> void:
	var padre: CharacterBody2D = find_child("Padre", true, false)
	var global = get_node_or_null("/root/Global")
	
	# Solo reproduce el despertar y el diálogo la primera vez que entra tras desmayarse
	if global == null or not global.padre_ya_desperto:
		if global:
			global.padre_ya_desperto = true
		
		if padre:
			padre.puede_moverse = false
		
		var capa := CanvasLayer.new()
		capa.layer = 20
		var telon := ColorRect.new()
		telon.color = Color(0, 0, 0, 1.0)
		telon.size = Vector2(1152, 648)
		capa.add_child(telon)
		add_child(capa)
		
		var tween := create_tween()
		tween.tween_property(telon, "color:a", 0.0, 1.5)
		await tween.finished
		capa.queue_free()
		
		var sistema = get_node_or_null("/root/SistemaDe_dialogo")
		if sistema:
			sistema.iniciar_dialogo([
				{"nombre": "Papá", "texto": "Ugh... mi cabeza... ¿Cómo volví a aparecer aquí en la escuela?", "lado": "izq", "retrato": retrato_padre_aturdido},
				{"nombre": "Papá", "texto": "Eso que vi en el bosque no era Elena... Tengo que ir al pueblo a buscar ayuda ahora mismo.", "lado": "izq", "retrato": retrato_padre_decidido}
			], padre)
			await sistema.dialogo_terminado
		elif padre:
			padre.puede_moverse = true
	
	# Asegura que el objetivo siempre se muestre actualizado aunque regrese después
	var tarea = find_child("Tarea", true, false)
	if tarea:
		tarea.text = nueva_mision
