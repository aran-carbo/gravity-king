@tool
extends CharacterBody2D

# --- ATRIBUTOS ---
@export var vida: int = 2
@export var velocidad: float = 40.0
@export var dano: int = 1

# --- DETECCIÓN DE DISTANCIA ---
@export_range(30.0, 500.0, 5.0) var distancia_deteccion: float = 120.0:
	set(valor):
		distancia_deteccion = valor
		queue_redraw() # Redibuja el círculo en el editor si cambias el valor

@export var mostrar_rango_en_editor: bool = true:
	set(valor):
		mostrar_rango_en_editor = valor
		queue_redraw()

# --- RETROCESO Y REBOTE ---
@export var fuerza_retroceso: float = 240.0
@export var fuerza_rebote_choque: float = 180.0
@export var duracion_retroceso: float = 0.2
var en_retroceso: bool = false

var jugador: Node2D = null
var tiempo_flotando: float = 0.0

@onready var hurtbox = $Hurtbox
@onready var hitbox_jugador = $HitboxJugador


func _ready():
	# Si estamos en el editor de Godot, evitamos ejecutar la lógica de juego
	if Engine.is_editor_hint():
		return

	jugador = get_tree().get_first_node_in_group("jugador")
	
	if not hitbox_jugador.body_entered.is_connected(_on_hitbox_jugador_body_entered):
		hitbox_jugador.body_entered.connect(_on_hitbox_jugador_body_entered)


func _physics_process(delta):
	if Engine.is_editor_hint():
		return

	# 1. Si está rebotando por un golpe, frena su inercia
	if en_retroceso:
		velocity = velocity.move_toward(Vector2.ZERO, 700.0 * delta)
		move_and_slide()
		return

	if jugador == null:
		return

	var distancia = global_position.distance_to(jugador.global_position)

	# 2. Comprobación de distancia
	if distancia <= distancia_deteccion:
		# PERSIGUE: vuela directo hacia el jugador
		var direccion = (jugador.global_position - global_position).normalized()
		velocity = direccion * velocidad
	else:
		# DEJA DE SEGUIR: frena en seco el avance hacia ti y flota suavemente arriba y abajo
		tiempo_flotando += delta * 4.0
		var flotacion_suave = sin(tiempo_flotando) * 12.0
		velocity = Vector2(
			move_toward(velocity.x, 0.0, 300.0 * delta),
			move_toward(velocity.y, flotacion_suave, 300.0 * delta)
		)

	move_and_slide()


# Dibuja el radio de detección en el editor 2D para calibrar la distancia visualmente
func _draw():
	if Engine.is_editor_hint() and mostrar_rango_en_editor:
		draw_circle(Vector2.ZERO, distancia_deteccion, Color(1, 0.2, 0.2, 0.15))
		draw_arc(Vector2.ZERO, distancia_deteccion, 0, TAU, 32, Color(1, 0.2, 0.2, 0.6), 1.5)


func recibir_dano(cantidad: int):
	vida -= cantidad
	aplicar_retroceso(fuerza_retroceso)

	var tween = create_tween()
	tween.tween_property(self, "modulate", Color.RED, 0.08)
	tween.tween_property(self, "modulate", Color.WHITE, 0.08)

	if vida <= 0:
		morir()


func _on_hitbox_jugador_body_entered(body):
	if en_retroceso:
		return

	if body.has_method("recibir_dano"):
		body.recibir_dano(dano)
		aplicar_retroceso(fuerza_rebote_choque)


func aplicar_retroceso(fuerza: float):
	if jugador != null:
		var direccion_empuje = (global_position - jugador.global_position).normalized()
		if direccion_empuje == Vector2.ZERO:
			direccion_empuje = Vector2.UP
		velocity = direccion_empuje * fuerza
	else:
		velocity = Vector2.UP * fuerza

	en_retroceso = true
	await get_tree().create_timer(duracion_retroceso).timeout
	en_retroceso = false


func morir():
	queue_free()
