extends Node

var player

var target_position: Vector2
var moving_to_target := false

func _ready():
	player = get_parent()
	target_position = player.global_position

func _input(event):
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			target_position = player.get_global_mouse_position()
			moving_to_target = true

func _physics_process(_delta):
	if not moving_to_target:
		player.velocity = Vector2.ZERO
		player.move_and_slide()
		return

	var direction = target_position - player.global_position

	if direction.length() <= 5:
		player.global_position = target_position
		player.velocity = Vector2.ZERO
		moving_to_target = false
	else:
		player.velocity = direction.normalized() * player.SPEED

	player.move_and_slide()

func on_activated():
	player.mode_label.text = "Modo: tap/click simple"
