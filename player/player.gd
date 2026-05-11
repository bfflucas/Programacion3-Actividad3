extends CharacterBody2D

#1. Aprieto una tecla.
#2. Godot detecta esa tecla en _input(event).
#3. Se cambia la variable control_mode y actualiza el Label.
#4. En _physics_process, el match mira que modo esta activo y
#   segun ese modo, llama a una funcion de movimiento distinta. 

enum ControlMode {
	FOLLOW_MOUSE,
	TAP_SIMPLE,
	KEYBOARD_POLLING_COLLIDE,
	KEYBOARD_EVENTS
}

var follow_camera := false

@export var SPEED: float = 160
@export var MAX_HEALTH: float = 100
@export var STOP_DISTANCE: float = 20
@export var camera: Camera2D
@export var camera_fixed_parent: Node
@export var help_label: Label
@export var mode_label: Label 
@export var camera_label: Label

@onready var health = MAX_HEALTH


var dead = false

var control_mode: ControlMode = ControlMode.KEYBOARD_EVENTS #indica que modo esta activo

var target_position: Vector2
var moving_to_target := false
var event_input_direction := Vector2.ZERO

signal health_change
signal im_dead

func _ready():
	target_position = global_position
	emit_signal("health_change", health)
	update_mode_label() #dice en pantalla que modo esta activo
	update_help_label()
	update_camera_label()

func _input(event):  #aca cambio los modos de control
	if dead:
		return

	if event.is_action_pressed("control_mouse"):  
		control_mode = ControlMode.FOLLOW_MOUSE
		update_mode_label() 

	if event.is_action_pressed("control_tap"):
		control_mode = ControlMode.TAP_SIMPLE
		update_mode_label()

	if event.is_action_pressed("control_polling"):
		control_mode = ControlMode.KEYBOARD_POLLING_COLLIDE
		update_mode_label()

	if event.is_action_pressed("control_events"):
		control_mode = ControlMode.KEYBOARD_EVENTS
		update_mode_label()

	if control_mode == ControlMode.TAP_SIMPLE:
		if event is InputEventMouseButton:
			if event.pressed and event.button_index == MOUSE_BUTTON_LEFT: #si hago click izquierdo
				target_position = get_global_mouse_position() #posicion del mouse
				moving_to_target = true  #activo bandera

	if control_mode == ControlMode.KEYBOARD_EVENTS:
		update_event_input(event)
		
	if event.is_action_pressed("switch_camera"):
		switch_camera_mode()
	
func _physics_process(delta):
	if dead:
		return

	match control_mode:
		ControlMode.FOLLOW_MOUSE:
			control_follow_mouse()

		ControlMode.TAP_SIMPLE:
			control_tap_simple()

		ControlMode.KEYBOARD_POLLING_COLLIDE:
			control_keyboard_polling_collide(delta)
		#Polling: pregunta constantemente qué teclas están apretadas.
		
		ControlMode.KEYBOARD_EVENTS:
			control_keyboard_events()
		#espero a que ocurra un evento

func control_follow_mouse():
	#calcula donde esta el mouse y hacia donde debe moverse el jugador
	var mouse_pos = get_global_mouse_position()
	var direction = mouse_pos - global_position

	if direction.length() > STOP_DISTANCE: #si esta mas lejos se mueve
		velocity = direction.normalized() * SPEED
	else:
		velocity = Vector2.ZERO

	move_and_slide()

func control_tap_simple():
	if not moving_to_target:  #si no estoy yendo al destino
		velocity = Vector2.ZERO  #velocidad se pone en cero
		move_and_slide()
		return

	var direction = target_position - global_position #calcula vector desde el jugador hasta el destino

	if direction.length() <= 5: #uso 5 porque si espero llegar exactamente a 0, el personaje puede pasarse un poquito o vibrar cerca del destino
		global_position = target_position
		velocity = Vector2.ZERO
		moving_to_target = false
	else:
		velocity = direction.normalized() * SPEED

	move_and_slide()

func control_keyboard_polling_collide(delta): #se ejecuta en todos los frames
	var motion = Input.get_vector("move_left", "move_right", "move_up", "move_bottom")

	#Solo normalizo si supera longitud 1 para mantener sensibilidad analógica
	#y evitar diagonales más rápidas
	if motion.length() > 1:
		motion = motion.normalized()
		
	#mover en esta dirección a esta velocidad teniendo en cuenta el tiempo del frame
	move_and_collide(motion * SPEED * delta)

func control_keyboard_events():
	var dir = event_input_direction

	if dir.length() > 0:
		dir = dir.normalized()

	velocity = dir * SPEED
	move_and_slide()

func update_event_input(event): #funcion que se encarga del teclado por eventos
	if event.is_action_pressed("move_left"):
		event_input_direction.x = -1
	elif event.is_action_pressed("move_right"):
		event_input_direction.x = 1
	#para que el movimiento no quede roto cuando hay varias teclas presionadas al mismo tiempo:	
	elif event.is_action_released("move_left") or event.is_action_released("move_right"): 
		event_input_direction.x = Input.get_axis("move_left", "move_right") #calculo el estado actual de las teclas

	if event.is_action_pressed("move_up"):
		event_input_direction.y = -1
	elif event.is_action_pressed("move_bottom"):
		event_input_direction.y = 1
	elif event.is_action_released("move_up") or event.is_action_released("move_bottom"):
		event_input_direction.y = Input.get_axis("move_up", "move_bottom")

func update_mode_label():
	if mode_label == null:
		return

	match control_mode:
		ControlMode.FOLLOW_MOUSE:
			mode_label.text = "Modo: siguiendo el mouse"
		ControlMode.TAP_SIMPLE:
			mode_label.text = "Modo: tap/click simple"
		ControlMode.KEYBOARD_POLLING_COLLIDE:
			mode_label.text = "Modo: teclado polling + move_and_collide"
		ControlMode.KEYBOARD_EVENTS:
			mode_label.text = "Modo: teclado por eventos"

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

func switch_camera_mode():
	if camera == null or camera_fixed_parent == null:
		print("Falta asignar camera o camera_fixed_parent en el Inspector")
		return

	follow_camera = !follow_camera

	var cam_global_pos = camera.global_position

	if follow_camera:
		camera.get_parent().remove_child(camera)
		add_child(camera)
		camera.global_position = cam_global_pos
		camera.position = Vector2.ZERO
		print("Camara atada al Player")
	else:
		camera.get_parent().remove_child(camera)
		camera_fixed_parent.add_child(camera)
		camera.global_position = cam_global_pos
		print("Camara fija")
	
	update_camera_label()	

func update_help_label():
	if help_label == null:
		return

	help_label.text = "1=Mouse  2=Tap  3=Polling   4=Eventos   5=Cambiar camara"

func update_camera_label():
	if camera_label == null:
		return

	if follow_camera:
		camera_label.text = "Camara: movil"
	else:
		camera_label.text = "Camara: fija"
