extends AnimatableBody3D

@export var move_offset: Vector3 = Vector3(0, 5, 0)

## Tiempo que tarda en llegar al destino
@export var travel_time: float = 2.0

## Tiempo que espera la plataforma en cada extremo
@export var pause_time: float = 0.5


## --- LÓGICA INTERNA ---
var start_position: Vector3
var end_position: Vector3


func _ready():
	# 1. Guardar las posiciones de inicio y fin
	start_position = global_position
	end_position = global_position + move_offset
	
	# 2. Iniciar el bucle de movimiento
	_start_movement_loop()


func _start_movement_loop():
	var tween = create_tween()
	tween.set_loops()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)

	
	# 1. Moverse a la posición final
	tween.tween_property(self, "global_position", end_position, travel_time)
	
	# 2. Esperar en el final
	tween.tween_interval(pause_time)
	
	# 3. Moverse de vuelta a la posición inicial
	tween.tween_property(self, "global_position", start_position, travel_time)
	
	# 4. Esperar en el inicio
	tween.tween_interval(pause_time)
