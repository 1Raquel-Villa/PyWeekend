extends CharacterBody2D

const speed = 100
var current_dir = "none"
var puede_moverse: bool = true

func _physics_process(delta):
	player_movement(delta)
	
func player_movement(delta):
	if not puede_moverse:
		velocity = Vector2.ZERO   # frena cualquier inercia residual
		move_and_slide()
		return                    # no lee input, no se mueve
	if Input.is_action_pressed("ui_right"):
		current_dir = "right"
		play_anim(1)
		velocity.x = speed
		velocity.y = 0
	elif Input.is_action_pressed("ui_left"):
		current_dir = "left"
		play_anim(1)
		velocity.x = -speed
		velocity.y = 0
	elif Input.is_action_pressed("ui_down"):
		current_dir = "down"
		play_anim(1)
		velocity.y = speed
		velocity.x = 0
	elif Input.is_action_pressed("ui_up"):
		current_dir = "up"
		play_anim(1)
		velocity.y = -speed
		velocity.x = 0
	else:
		play_anim(0)
		velocity.x = 0
		velocity.y = 0
	move_and_slide()

func play_anim(movement):
	var dir = current_dir
	var anim = $AnimatedSprite2D 
	
	if dir == "right":
		anim.flip_h = false
		if movement == 1:
			anim.play ("Adelante")
		elif movement == 0:
			anim.play("Default_adelante")
	
	if dir == "left":
		anim.flip_h = false
		if movement == 1:
			anim.play ("Atrás")
		elif movement == 0:
			anim.play("Default_atrás")
			
	if dir == "up":
		anim.flip_h = false
		if movement == 1:
			anim.play ("Arriba")
		elif movement == 0:
			anim.play("Default_arriba")
			
	if dir == "down":
		anim.flip_h = false
		if movement == 1:
			anim.play ("Abajo")
		elif movement == 0:
			anim.play("Default")
