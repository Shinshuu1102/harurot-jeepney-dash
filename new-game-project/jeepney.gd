extends CharacterBody2D

const GRAVITY : int = 4000
const JUMP_SPEED : int = -1800

func _physics_process(delta):
	velocity.y += GRAVITY * delta

	if is_on_floor():
		if Input.is_action_just_pressed("ui_accept"):
			velocity.y = JUMP_SPEED
		else:
			$AnimatedSprite2D.play("running")
	else:
		$AnimatedSprite2D.play("jump")

	move_and_slide()
