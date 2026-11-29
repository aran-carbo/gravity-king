extends CharacterBody2D

# --- VIDA Y CURACIÓN ---
@export var vida_maxima: int = 5
var vida_actual: int
var invulnerable: bool = false
@export var tiempo_invulnerabilidad: float = 1.0

@export var golpes_para_curar: int = 5
var golpes_actuales: int = 0

@onready var hud = get_node_or_null("HUD")

# --- RETROCESO AL RECIBIR DAÑO (KNOCKBACK) ---
@export var fuerza_retroceso_x: float = 180.0
@export var fuerza_retroceso_y: float = 160.0
@export var duracion_retroceso: float = 0.25
var tiempo_retroceso: float = 0.0

# --- ATURDIMIENTO (STUN) ---
var aturdido: bool = false
@export var tiempo_aturdimiento: float = 0.45

# --- SUELO SEGURO (CHECKPOINT PINCHOS) ---
var ultimo_suelo_seguro: Vector2
var ultima_gravedad_segura: bool = false
var historial_suelo: Array[Vector2] = []
var historial_gravedad: Array[bool] = []
@export var margen_seguridad_frames: int = 20

# --- MOVIMIENTO ---
@export var velocidad: float = 85.0
@export var fuerza_salto: float = 225.0

# --- GRAVEDAD ---
@export var gravedad: float = 980.0
var gravedad_invertida: bool = false
var puede_cambiar_gravedad: bool = true

# --- DASH ---
@export var velocidad_dash: float = 250.0
@export var duracion_dash: float = 0.2
var puede_dash: bool = true
var haciendo_dash: bool = false
var direccion: int = 1

# --- CÁMARA ---
@onready var camera = $Camera2D
var tween_camara: Tween

@onready var animacion: AnimatedSprite2D = $AnimatedSprite2D

# --- ATAQUE ---
@onready var hitbox = $Hitbox
@onready var hitbox_shape = $Hitbox/CollisionShape2D

var puede_atacar: bool = true
var atacando: bool = false
@export var dano_ataque: int = 1
@export var tiempo_ataque: float = 0.2
@export var enfriamiento_ataque: float = 0.35


func _ready():
	add_to_group("jugador")
	ultimo_suelo_seguro = global_position
	ultima_gravedad_segura = gravedad_invertida

	vida_actual = vida_maxima
	golpes_actuales = 0

	if hud:
		hud.actualizar_vidas(vida_actual, false)

	if hitbox_shape:
		hitbox_shape.disabled = true
	if hitbox:
		hitbox.area_entered.connect(_on_hitbox_area_entered)
	if owner != null and owner.scene_file_path != "":
		Guardado.guardar_nivel(owner.scene_file_path)


func _physics_process(delta):
	if tiempo_retroceso > 0.0:
		tiempo_retroceso -= delta

	if not aturdido:
		# CAMBIAR GRAVEDAD (requiere haber tocado el suelo/techo)
		if Input.is_action_just_pressed("cambiar_gravedad") and puede_cambiar_gravedad:
			puede_cambiar_gravedad = false
			gravedad_invertida = !gravedad_invertida
			up_direction = Vector2.DOWN if gravedad_invertida else Vector2.UP

			if tween_camara != null and tween_camara.is_running():
				tween_camara.kill()

			var destino = PI if gravedad_invertida else 0.0
			tween_camara = create_tween()
			tween_camara.tween_property(camera, "rotation", destino, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

		# MOVIMIENTO LATERAL
		var input = Input.get_axis("mover_izquierda", "mover_derecha")

		if input != 0:
			direccion = sign(input)
			if hitbox and not atacando:
				hitbox.scale.x = direccion

		if not haciendo_dash:
			velocity.x = input * velocidad

		# SALTO
		if Input.is_action_just_pressed("saltar") and is_on_floor():
			velocity.y = fuerza_salto if gravedad_invertida else -fuerza_salto

		# DASH
		if Input.is_action_just_pressed("dash") and puede_dash:
			hacer_dash()

		# ATAQUE
		if Input.is_action_just_pressed("atacar") and puede_atacar:
			atacar()

		# CURACIÓN (con 5 golpes cargados y vida incompleta)
		if Input.is_action_just_pressed("curar") and tiene_curacion_lista() and vida_actual < vida_maxima:
			curar()
	else:
		# Solo frena en seco cuando ya ha terminado el impulso del retroceso
		if not haciendo_dash and tiempo_retroceso <= 0.0:
			velocity.x = 0.0

	# GRAVEDAD
	if not is_on_floor() and not haciendo_dash:
		if gravedad_invertida:
			velocity.y -= gravedad * delta
		else:
			velocity.y += gravedad * delta

	move_and_slide()
	
	# ANIMACIÓN DE CAMINAR
	animacion.flip_h = direccion < 0 # Si tu dibujo mira al revés, cámbialo a: direccion > 0

	if is_on_floor() and velocity.x != 0 and not haciendo_dash and not aturdido:
		animacion.play("caminar") # Cambia "caminar" por "default" si no le cambiaste el nombre
	else:
		animacion.stop()
		animacion.frame = 0

	# REGISTRO DE SUELO SEGURO Y RECARGA DE GRAVEDAD
	if is_on_floor() and not aturdido:
		puede_cambiar_gravedad = true
		historial_suelo.append(global_position)
		historial_gravedad.append(gravedad_invertida)

		if historial_suelo.size() > margen_seguridad_frames:
			historial_suelo.pop_front()
			historial_gravedad.pop_front()

		ultimo_suelo_seguro = historial_suelo[0]
		ultima_gravedad_segura = historial_gravedad[0]
	else:
		historial_suelo.clear()
		historial_gravedad.clear()


func hacer_dash():
	puede_dash = false
	haciendo_dash = true
	velocity = Vector2(direccion * velocidad_dash, 0)

	await get_tree().create_timer(duracion_dash).timeout
	haciendo_dash = false

	await get_tree().create_timer(0.5).timeout
	puede_dash = true


func atacar():
	puede_atacar = false
	atacando = true

	var mirando_arriba = Input.is_key_pressed(KEY_W) or (InputMap.has_action("arriba") and Input.is_action_pressed("arriba"))

	if mirando_arriba:
		hitbox.rotation = PI / 2 if gravedad_invertida else -PI / 2
		hitbox.scale.x = 1.0
	else:
		hitbox.rotation = 0.0
		hitbox.scale.x = direccion

	hitbox_shape.disabled = false
	modulate = Color(1.5, 1.5, 0.5)

	await get_tree().create_timer(tiempo_ataque).timeout
	hitbox_shape.disabled = true
	modulate = Color.WHITE

	hitbox.rotation = 0.0
	hitbox.scale.x = direccion
	atacando = false

	await get_tree().create_timer(enfriamiento_ataque - tiempo_ataque).timeout
	puede_atacar = true


func _on_hitbox_area_entered(area):
	var entidad = area.get_parent()
	if entidad.has_method("recibir_dano"):
		entidad.recibir_dano(dano_ataque)
		registrar_golpe()


func registrar_golpe():
	if golpes_actuales < golpes_para_curar:
		golpes_actuales += 1
		if hud:
			hud.actualizar_vidas(vida_actual, tiene_curacion_lista())


func tiene_curacion_lista() -> bool:
	return golpes_actuales >= golpes_para_curar


func curar():
	golpes_actuales = 0
	vida_actual = min(vida_actual + 1, vida_maxima)

	if hud:
		hud.actualizar_vidas(vida_actual, false)

	var tween = create_tween()
	tween.tween_property(self, "modulate", Color(0.5, 2.0, 0.5), 0.1)
	tween.tween_property(self, "modulate", Color.WHITE, 0.15)


func recibir_dano(cantidad: int, origen: Vector2 = Vector2.INF):
	if invulnerable:
		return

	vida_actual -= cantidad
	if hud:
		hud.actualizar_vidas(vida_actual, tiene_curacion_lista())

	if vida_actual <= 0:
		morir()
	else:
		activar_invulnerabilidad()

		# Calcula hacia qué lado empujar a la seta respecto al enemigo
		var mi_pos = global_position
		var col = find_child("CollisionShape2D", true, false)
		if col is Node2D:
			mi_pos = col.global_position

		var dir_empuje: float = 0.0
		if origen != Vector2.INF:
			dir_empuje = sign(mi_pos.x - origen.x)

		# Si no hay posición de origen, empuja hacia atrás respecto a donde mira
		if dir_empuje == 0.0:
			dir_empuje = -direccion

		var salto_y = fuerza_retroceso_y if gravedad_invertida else -fuerza_retroceso_y
		aturdir(Vector2(dir_empuje * fuerza_retroceso_x, salto_y))


func caer_en_pinchos(dano: int = 1):
	recibir_dano(dano)
	if vida_actual > 0:
		tiempo_retroceso = 0.0
		velocity = Vector2.ZERO
		global_position = ultimo_suelo_seguro

		# Restaura la gravedad, la dirección del suelo y la cámara del checkpoint
		gravedad_invertida = ultima_gravedad_segura
		up_direction = Vector2.DOWN if gravedad_invertida else Vector2.UP
		puede_cambiar_gravedad = true

		if tween_camara != null and tween_camara.is_running():
			tween_camara.kill()

		var destino = PI if gravedad_invertida else 0.0
		tween_camara = create_tween()
		tween_camara.tween_property(camera, "rotation", destino, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

		aturdir()


func aturdir(empuje: Vector2 = Vector2.ZERO):
	aturdido = true
	haciendo_dash = false
	velocity = empuje
	if empuje != Vector2.ZERO:
		tiempo_retroceso = duracion_retroceso
	await get_tree().create_timer(tiempo_aturdimiento).timeout
	aturdido = false


func activar_invulnerabilidad():
	invulnerable = true
	var tween = create_tween().set_loops(4)
	tween.tween_property(self, "modulate:a", 0.3, 0.1)
	tween.tween_property(self, "modulate:a", 1.0, 0.1)

	await get_tree().create_timer(tiempo_invulnerabilidad).timeout
	invulnerable = false
	modulate.a = 1.0


func morir():
	if hud:
		hud.actualizar_vidas(0, false)
	get_tree().reload_current_scene()
