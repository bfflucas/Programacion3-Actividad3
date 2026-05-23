extends Node

var player

func _ready():
	player = get_parent()

func _physics_process(delta):
	var motion = Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_bottom"
	)

	if motion.length() > 1:
		motion = motion.normalized()

	player.move_and_collide(motion * player.SPEED * delta)

func on_activated():
	player.mode_label.text = "Modo: polling + move_and_collide"
