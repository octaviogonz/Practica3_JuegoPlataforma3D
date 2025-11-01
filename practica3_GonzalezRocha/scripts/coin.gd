extends Area3D

@onready var sfx_collect: AudioStreamPlayer3D = $SfxCollect
@onready var mesh: MeshInstance3D = $MeshInstance3D
@onready var collision: CollisionShape3D = $CollisionShape3D

func _ready():
	# Conectar la señal "body_entered" a nuestra función
	body_entered.connect(_on_body_entered)

# Esta función se llama sola cuando algo entra al Area3D
func _on_body_entered(body):
	# Si lo que entró es el jugador (que está en el grupo "player")
	if body.is_in_group("player"):

		# 1. Llamar al GameManager para sumar puntos
		GameManager.add_score(1)

		# 2. Desactivar colisión y esconder la malla (para no cogerla 2 veces)
		collision.set_deferred("disabled" , true)
		mesh.visible = false

		# 3. Reproducir el sonido
		sfx_collect.play()

		# 4. Esperar a que el sonido termine antes de borrar la moneda
		await sfx_collect.finished

		# 5. Borrarse a sí misma
		call_deferred("queue_free")
