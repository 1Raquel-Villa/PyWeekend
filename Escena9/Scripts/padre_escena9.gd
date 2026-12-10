extends "res://Animaciones/jugador_padre.gd"

@export var velocidad: float = 135.0

func player_movement(_delta):
	if Input.is_action_pressed("ui_right") or Input.is_physical_key_pressed(KEY_D):
		current_dir = "right"
		velocity = Vector2(velocidad, 0)
		play_anim(1)

	elif Input.is_action_pressed("ui_left") or Input.is_physical_key_pressed(KEY_A):
		current_dir = "left"
		velocity = Vector2(-velocidad, 0)
		play_anim(1)

	elif Input.is_action_pressed("ui_down") or Input.is_physical_key_pressed(KEY_S):
		current_dir = "down"
		velocity = Vector2(0, velocidad)
		play_anim(1)

	elif Input.is_action_pressed("ui_up") or Input.is_physical_key_pressed(KEY_W):
		current_dir = "up"
		velocity = Vector2(0, -velocidad)
		play_anim(1)

	else:
		velocity = Vector2.ZERO
		play_anim(0)

	move_and_slide()
