extends RigidBody3D

## --- Variables de Configuración ---
@export var FALL_DELAY: float = 0.5 
@export var RESET_TIME: float = 3.0 

## Variable para guardar la posición y rotación inicial
var initial_transform: Transform3D

## Variable para saber si la plataforma ya ha sido activada
var is_triggered: bool = false

## Referencias a los nodos que necesitamos controlar
@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var mesh: MeshInstance3D = $MeshInstance3D
@onready var detector_area: Area3D = $DetectorArea
@onready var sfx_crugido: AudioStreamPlayer3D = $SfxCrugido


func _ready():
	initial_transform = global_transform
	detector_area.body_entered.connect(_on_detector_body_entered)


func _on_detector_body_entered(body):
	if not body.is_in_group("player") or is_triggered:
		return
		
	is_triggered = true
	

	detector_area.set_deferred("monitoring", false)
	
	sfx_crugido.play()
	
	await get_tree().create_timer(FALL_DELAY).timeout
	
	# 5. ¡AHORA SÍ, A CAERSE!
	set_collision_layer_value(1, false)
	freeze = false
	
	# --- ESPERAR PARA REAPARECER ---
	await get_tree().create_timer(RESET_TIME).timeout
	
	freeze = true
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	global_transform = initial_transform
	set_collision_layer_value(1, true)
	
	# Reactivar el detector
	detector_area.set_deferred("monitoring", true)
	
	is_triggered = false
