extends CharacterBody2D

@export var SPEED: float = 160
@export var MAX_HEALTH: float = 100
@export var camera: Camera2D
@export var camera_fixed_parent: Node


@export var mode_label: Label
@export var camera_label: Label
@export var help_label: Label

@onready var health = MAX_HEALTH

var dead = false
var follow_camera := false
var modes: Array[Node] = []

signal health_change
signal im_dead

func _ready():
	for child in get_children():
		if child.is_in_group("control_mode"):
			modes.append(child)
	set_mode(0)
	
	emit_signal("health_change", health)
	update_camera_label()
	update_help_label()

func hurt(amount):
	health = clamp(health - amount, 0, MAX_HEALTH)

	if health <= 0:
		if !dead:
			emit_signal("im_dead")
			dead = true
			set_physics_process(false)

		health = 0
		return

	emit_signal("health_change", health)

func set_mode(index: int):

	if index < 0 or index >= modes.size():
		return

	for i in modes.size():

		var active = (i == index)

		modes[i].set_process(active)
		modes[i].set_physics_process(active)
		modes[i].set_process_input(active)

	if modes[index].has_method("on_activated"):
		modes[index].on_activated()

func _input(event):
	if dead:
		return

	if event.is_action_pressed("control_mouse"):
		set_mode(0)

	if event.is_action_pressed("control_tap"):
		set_mode(1)

	if event.is_action_pressed("control_polling"):
		set_mode(2)

	if event.is_action_pressed("control_events"):
		set_mode(3)

	if event.is_action_pressed("switch_camera"):
		switch_camera_mode()

func switch_camera_mode():
	if camera == null or camera_fixed_parent == null:
		return

	follow_camera = !follow_camera

	var cam_global_pos = camera.global_position

	if follow_camera:
		camera.get_parent().remove_child(camera)
		add_child(camera)
		camera.global_position = cam_global_pos
		camera.position = Vector2.ZERO
	else:
		camera.get_parent().remove_child(camera)
		camera_fixed_parent.add_child(camera)
		camera.global_position = cam_global_pos

	update_camera_label()


func update_camera_label():
	if camera_label == null:
		return

	if follow_camera:
		camera_label.text = "Camara: movil"
	else:
		camera_label.text = "Camara: fija"

func update_help_label():
	if help_label == null:
		return

	help_label.text = "1=Mouse  2=Tap  3=Polling  4=Eventos  5=Camara"
