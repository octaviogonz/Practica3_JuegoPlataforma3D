extends CharacterBody3D

## --- Estados del Jugador ---
enum State {
	IDLE,
	WALK,
	RUN,
	JUMP,
	FALL
}

## --- Nodos Requeridos ---
@export var mesh_node: Node3D
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var sfx_jump: AudioStreamPlayer3D = $SfxJump
@onready var sfx_steps: AudioStreamPlayer3D = $SfxSteps

## --- Constantes de Movimiento ---
@export_group("Velocidades")
@export var WALK_SPEED: float = 3.5
@export var RUN_SPEED: float = 7.0

@export_group("Salto")
@export var JUMP_VELOCITY: float = 5.0
@export var RUN_JUMP_VELOCITY: float = 6.5
@export var JUMP_GRAVITY_MULTIPLIER: float = 0.6 

@export_group("Cámara")
@export var MOUSE_SENSITIVITY: float = 0.2

@export_group("Mundo")
@export var death_y_threshold: float = -20.0

@export_group("Interpolación (Suavizado)")
@export var ACCELERATION: float = 10.0
@export var DECELERATION: float = 12.0
@export var ROTATION_SPEED: float = 10.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

var current_state: State = State.IDLE
var previous_state: State = State.IDLE

var initial_position: Vector3


func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	initial_position = global_position

func _unhandled_input(event: InputEvent):
	if event is InputEventMouseMotion:
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			spring_arm.rotate_y(deg_to_rad(-event.relative.x * MOUSE_SENSITIVITY))
			
	if event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _physics_process(delta: float) -> void:
	
	# 1. Aplicar gravedad (con salto variable)
	if not is_on_floor():
		if velocity.y > 0 and Input.is_action_pressed("jump"):
			velocity.y -= (gravity * JUMP_GRAVITY_MULTIPLIER) * delta
		else:
			velocity.y -= gravity * delta

	# 2. Obtener la entrada del jugador
	var input_dir_2d := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var is_running: bool = Input.is_action_pressed("run")

	# 3. Manejar el salto
	if Input.is_action_just_pressed("jump") and is_on_floor():
		if is_running and input_dir_2d != Vector2.ZERO:
			velocity.y = RUN_JUMP_VELOCITY
		else:
			velocity.y = JUMP_VELOCITY

	# 4. Calcular la dirección 3D (relativa a la cámara)
	var cam_basis := get_viewport().get_camera_3d().global_transform.basis
	var direction := (cam_basis.z * -input_dir_2d.y + cam_basis.x * input_dir_2d.x)
	direction.y = 0
	direction = direction.normalized()

	# 5. Calcular la velocidad (con aceleración y deceleración)
	var target_speed = RUN_SPEED if is_running and direction != Vector3.ZERO else WALK_SPEED
	var target_velocity = direction * target_speed
	
	if direction != Vector3.ZERO:
		velocity.x = lerp(velocity.x, target_velocity.x, ACCELERATION * delta)
		velocity.z = lerp(velocity.z, target_velocity.z, ACCELERATION * delta)
	else:
		velocity.x = lerp(velocity.x, 0.0, DECELERATION * delta)
		velocity.z = lerp(velocity.z, 0.0, DECELERATION * delta)

	# 6. Rotar el personaje (la malla)
	if direction != Vector3.ZERO and mesh_node:
		var target_basis = Transform3D().looking_at(direction, Vector3.UP).basis
		mesh_node.basis = mesh_node.basis.slerp(target_basis, ROTATION_SPEED * delta)

	# 7. Actualizar el estado Y LA ANIMACIÓN
	_update_state_and_animation(direction, is_running)

	# 8. Mover el personaje
	move_and_slide()

	#9. Comprobar si hemos caído
	if global_position.y < death_y_threshold:
		_respawn()


func _update_state_and_animation(input_direction: Vector3, is_running: bool):
	if is_on_floor():
		if input_direction != Vector3.ZERO:
			if is_running:
				current_state = State.RUN
			else:
				current_state = State.WALK
		else:
			current_state = State.IDLE
	else:
		if velocity.y > 0:
			current_state = State.JUMP
		else:
			current_state = State.FALL

	if current_state == previous_state:
		return 

	previous_state = current_state

	match current_state:
		State.IDLE:
			anim_player.play("Idle")
			sfx_steps.stop()
		State.WALK:
			anim_player.play("Walk")
			sfx_steps.pitch_scale = 1.0
			if not sfx_steps.is_playing():
				sfx_steps.play()
		State.RUN:
			anim_player.play("Run")
			sfx_steps.pitch_scale = 1.3
			if not sfx_steps.is_playing():
				sfx_steps.play()
		State.JUMP:
			anim_player.play("Jump(Pose)")
			sfx_steps.stop()
			sfx_jump.play()
		State.FALL:
			anim_player.play("Fall(Pose)")
			sfx_steps.stop()
			sfx_jump.stop()


#Función para reaparecer
func _respawn():
	# 1. Detener toda velocidad (para no reaparecer y seguir cayendo)
	velocity = Vector3.ZERO
	# 2. Teletransportar al jugador a la posición inicial
	global_position = initial_position
