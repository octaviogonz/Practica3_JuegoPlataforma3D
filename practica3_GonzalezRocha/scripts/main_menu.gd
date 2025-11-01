extends Control

@onready var start_button: Button = $VBoxContainer/Button

func _ready():
	# Conectar la señal "pressed" (presionado) del botón a nuestra función
	start_button.pressed.connect(_on_start_button_pressed)

func _on_start_button_pressed():
	# Llamar al GameManager para que inicie el juego
	GameManager.start_game()
