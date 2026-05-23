extends Node

var player

func _ready():
	player = get_parent()

func _physics_process(delta):
	if player.dead:
		return

	var mouse_pos = player.get_global_mouse_position()
	var direction = mouse_pos - player.global_position
	var distance = direction.length()
	var step = player.SPEED * delta

	if distance > step:
		player.velocity = direction.normalized() * player.SPEED
	else:
		player.velocity = Vector2.ZERO

	player.move_and_slide()

func on_activated():
	if player.mode_label != null:
		player.mode_label.text = "Modo: siguiendo el mouse"
