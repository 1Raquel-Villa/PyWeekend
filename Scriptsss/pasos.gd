extends AudioStreamPlayer2D

# Tiempo entre pasos.
@export var intervalo_paso: float = 0.28

# Más alto = ignora micromovimientos (10–30 es razonable).
@export var umbral_movimiento: float = 20.0

# Volumen solo para este sonido. Prueba -10, -14 o -18.
@export var volumen_pasos_db: float = -14.0

@export var variacion_tono: float = 0.05

var padre: CharacterBody2D
var tiempo_hasta_paso := 0.0


func _ready() -> void:
	volume_db = volumen_pasos_db
	padre = get_parent() as CharacterBody2D

	if padre == null:
		push_error("SonidoPasos: el nodo padre debe ser un CharacterBody2D.")


func _physics_process(delta: float) -> void:
	if padre == null:
		return

	var moviendose := padre.velocity.length() > umbral_movimiento

	if moviendose:
		tiempo_hasta_paso -= delta
		if tiempo_hasta_paso <= 0.0:
			pitch_scale = randf_range(1.0 - variacion_tono, 1.0 + variacion_tono)
			play()
			tiempo_hasta_paso = intervalo_paso
	else:
		# CLAVE: corta cualquier paso que aún esté sonando.
		stop()
		tiempo_hasta_paso = 0.0
