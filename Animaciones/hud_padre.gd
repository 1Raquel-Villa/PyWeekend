extends CanvasLayer

@onready var objetivos: Control = $Objetivos
@onready var tarea_label: Label = $Objetivos/Tarea

func _ready() -> void:
	layer = 5
	follow_viewport_enabled = false
	if objetivos:
		objetivos.set_anchors_preset(Control.PRESET_TOP_LEFT)
		objetivos.position = Vector2(20, 20)
		objetivos.visible = true
		# Achica toda la caja y sus textos proporcionalmente al 75%
		objetivos.scale = Vector2(0.75, 0.75)
		objetivos.visible = true

func ocultar_hud() -> void:
	visible = false
