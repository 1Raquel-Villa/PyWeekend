extends PointLight2D

@export var intensidad: float = 0.6
@export var alcance: float = 280.0

@onready var jugador: Node2D = get_parent()

func _ready() -> void:
	top_level = true
	global_scale = Vector2.ONE
	global_position = jugador.global_position

	var degradado = Gradient.new()
	degradado.set_color(0, Color.WHITE)
	degradado.set_color(1, Color(0, 0, 0, 0))

	var textura = GradientTexture2D.new()
	textura.width = 512
	textura.height = 512
	textura.gradient = degradado
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(1.0, 0.5)

	texture = textura
	texture_scale = alcance / 256.0

	color = Color("#FFD8A8")
	energy = intensidad
	shadow_enabled = false
	enabled = true

func _process(_delta: float) -> void:
	global_position = jugador.global_position + Vector2(0, -8)
