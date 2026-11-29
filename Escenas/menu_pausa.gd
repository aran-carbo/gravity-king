extends CanvasLayer

@export_file("*.tscn") var ruta_menu_principal: String = "res://Escenas/menu_principal.tscn"

@onready var slider_volumen: HSlider = $PanelPausa/VBoxContainer/SliderVolumen
@onready var check_pantalla: CheckButton = $PanelPausa/VBoxContainer/CheckPantallaCompleta
@onready var boton_reanudar: Button = $PanelPausa/VBoxContainer/BotonReanudar
@onready var boton_menu: Button = $PanelPausa/VBoxContainer/BotonMenu


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

	boton_reanudar.pressed.connect(_on_reanudar_pressed)
	boton_menu.pressed.connect(_on_menu_pressed)
	slider_volumen.value_changed.connect(_on_volumen_changed)
	check_pantalla.toggled.connect(_on_pantalla_completa_toggled)


func _unhandled_input(event):
	# "ui_cancel" corresponde a la tecla Esc por defecto en Godot
	if event.is_action_pressed("ui_cancel"):
		# Solo permite abrir la pausa si hay un jugador en la escena (ignora el menú principal)
		if get_tree().get_first_node_in_group("jugador") != null:
			alternar_pausa()


func alternar_pausa():
	var pausar = not get_tree().paused
	get_tree().paused = pausar
	visible = pausar

	if pausar:
		sincronizar_ajustes()


func sincronizar_ajustes():
	var bus_master = AudioServer.get_bus_index("Master")
	slider_volumen.set_value_no_signal(db_to_linear(AudioServer.get_bus_volume_db(bus_master)))
	check_pantalla.set_pressed_no_signal(DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN)


func _on_reanudar_pressed():
	alternar_pausa()


func _on_menu_pressed():
	visible = false
	get_tree().paused = false
	get_tree().change_scene_to_file(ruta_menu_principal)


func _on_volumen_changed(valor: float):
	var bus_master = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_mute(bus_master, valor <= 0.01)
	AudioServer.set_bus_volume_db(bus_master, linear_to_db(valor))


func _on_pantalla_completa_toggled(activado: bool):
	if activado:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
