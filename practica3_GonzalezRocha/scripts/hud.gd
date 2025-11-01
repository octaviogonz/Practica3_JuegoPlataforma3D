extends Control

@onready var coin_label: Label = $CoinLabel

func _ready():
	# 1. Conectar esta interfaz a la señal "score_updated" del GameManager
	GameManager.score_updated.connect(_on_score_updated)

	# 2. Actualizar el label una vez al inicio
	_on_score_updated(GameManager.score)

# Esta función se llamará automáticamente cada vez que el GameManager emita la señal
func _on_score_updated(new_score: int):
	coin_label.text = "Monedas: " + str(new_score)
