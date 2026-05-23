extends Node

var player
var event_input_direction := Vector2.ZERO

func _ready():
	player = get_parent()

func _input(event):

	if event.is_action_pressed("move_left"):
		event_input_direction.x = -1

	elif event.is_action_pressed("move_right"):
		event_input_direction.x = 1

	elif event.is_action_released("move_left") or event.is_action_released("move_right"):
		event_input_direction.x = Input.get_axis("move_left", "move_right")

	if event.is_action_pressed("move_up"):
		event_input_direction.y = -1

	elif event.is_action_pressed("move_bottom"):
		event_input_direction.y = 1

	elif event.is_action_released("move_up") or event.is_action_released("move_bottom"):
		event_input_direction.y = Input.get_axis("move_up", "move_bottom")

func _physics_process(_delta):

	var dir = event_input_direction

	if dir.length() > 0:
		dir = dir.normalized()

	player.velocity = dir * player.SPEED
	player.move_and_slide()

func on_activated():
	player.mode_label.text = "Modo: teclado por eventos"
