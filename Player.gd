extends CharacterBody2D

# --- VIDA Y CURACIÓN ---
@export var vida_maxima: int = 5
var vida_actual: int
var invulnerable: bool = false
@export var tiempo_invulnerabilidad: float = 1.0

@export var golpes_para_curar: int = 5
var golpes_actuales: int = 0

@onready var hud = get_node_or_null("HUD")

# --- ATURDIMIENTO Y RETROCESO ---
var aturdido: bool = false
@export var tiempo_aturdimiento: float = 0.0

@export var fuerza_retroceso_x: float = 240.0
@export var fuerza_retroceso_y: float = 210.0
@export var duracion_retroceso: float = 0.25
var tiempo_retroceso: float = 0.0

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
@export var multiplicador_caida: float = 1.6
var gravedad_invertida: bool = false
var puede_cambiar_gravedad: bool = true

# --- DASH ---
@export var velocidad_dash: float = 250.0
@export var duracion_dash: float = 0.2
var puede_dash: bool = true
var haciendo_dash: bool = false
var direccion: int = 1

# --- CÁMARA ---
@onready var camera = get_node_or_null("Camera2D")
var tween_camara: Tween

# --- ATAQUE ---
@onready var hitbox = get_node_or_null("Hitbox")
@onready var hitbox_shape = get_node_or_null("Hitbox/CollisionShape2D")
var puede_atacar: bool = true
var atacando_arriba: bool = false
@export var dano_ataque: int = 1
@export var tiempo_ataque: float = 0.2
@export var enfriamiento_ataque: float = 0.35

# --- VISUAL Y ANIMACIONES ---
@onready var visual: Node2D = get_node_or_null("Visual")
@export var brazo_quieto: Node2D
@export var anim_ataque: AnimatedSprite2D


func _ready():
	# Estos valores se aplican automáticamente a TODOS los niveles al pulsar F5
	fuerza_salto = 20000.0
	scale = Vector2(80.0, 80.0)
	velocidad_dash = 21000.0
	add_to_group("jugador")
	ultimo_suelo_seguro = global_position
	ultima_gravedad_segura = gravedad_invertida

	vida_actual = vida_maxima
	golpes_actuales = 0

	if hud:
		hud.actualizar_vidas(vida_actual, false)

	# Busca automáticamente BrazoQuieto y Ataque dentro de Visual
	if visual != null:
		for hijo in visual.get_children():
			var nombre_limpio = hijo.name.strip_edges().to_lower()
			if brazo_quieto == null and nombre_limpio == "brazoquieto":
				brazo_quieto = hijo
			elif anim_ataque == null and nombre_limpio == "ataque" and hijo is AnimatedSprite2D:
				anim_ataque = hijo

	# Al empezar: brazo quieto visible y brazo de ataque oculto y detenido
	if brazo_quieto:
		brazo_quieto.visible = true
	if anim_ataque:
		anim_ataque.stop()
		anim_ataque.visible = false

	if hitbox_shape:
		hitbox_shape.disabled = true
	if hitbox and not hitbox.area_entered.is_connected(_on_hitbox_area_entered):
		hitbox.area_entered.connect(_on_hitbox_area_entered)

	if owner != null and owner.scene_file_path != "":
		if has_node("/root/Guardado"):
			get_node("/root/Guardado").guardar_nivel(owner.scene_file_path)


func _physics_process(delta):
	# GESTIÓN DEL RETROCESO Y CONTROLES
	if tiempo_retroceso > 0.0:
		tiempo_retroceso -= delta
	elif aturdido:
		velocity.x = 0.0
	else:
		# CAMBIAR GRAVEDAD
		if Input.is_action_just_pressed("cambiar_gravedad") and puede_cambiar_gravedad:
			puede_cambiar_gravedad = false
			gravedad_invertida = !gravedad_invertida
			up_direction = Vector2.DOWN if gravedad_invertida else Vector2.UP
			girar_camara(0.5)

		# MOVIMIENTO LATERAL
		var input = Input.get_axis("mover_izquierda", "mover_derecha")

		if input != 0:
			direccion = sign(input)
			if hitbox and not atacando_arriba:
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

		# CURACIÓN
		if InputMap.has_action("curar") and Input.is_action_just_pressed("curar"):
			if tiene_curacion_lista() and vida_actual < vida_maxima:
				curar()

	# GRAVEDAD CON MULTIPLICADOR DE CAÍDA
	if not is_on_floor() and not haciendo_dash:
		if gravedad_invertida:
			var mult = multiplicador_caida if velocity.y < 0.0 else 1.0
			velocity.y -= gravedad * mult * delta
		else:
			var mult = multiplicador_caida if velocity.y > 0.0 else 1.0
			velocity.y += gravedad * mult * delta

	move_and_slide()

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

	# GIRAR VISUAL Y ANIMAR SOLO LAS PIERNAS AL CAMINAR
	if visual != null:
		visual.scale.x = abs(visual.scale.x) * direccion
		visual.scale.y = -abs(visual.scale.y) if gravedad_invertida else abs(visual.scale.y)

		var esta_caminando = is_on_floor() and abs(velocity.x) > 1.0 and not haciendo_dash and not aturdido and tiempo_retroceso <= 0.0

		for capa in visual.get_children():
			var nombre_capa = capa.name.strip_edges().to_lower()
			# Nunca animar al caminar ni Ataque ni BrazoQuieto
			if capa == anim_ataque or capa == brazo_quieto or "ataque" in nombre_capa or "brazo" in nombre_capa:
				continue

			if capa is AnimatedSprite2D:
				if esta_caminando:
					if capa.sprite_frames != null and capa.sprite_frames.has_animation("caminar"):
						capa.play("caminar")
					elif capa.sprite_frames != null and capa.sprite_frames.get_animation_names().size() > 0:
						capa.play(capa.sprite_frames.get_animation_names()[0])
				else:
					capa.stop()
					capa.frame = 0


func girar_camara(duracion: float):
	if camera == null:
		return

	if tween_camara != null and tween_camara.is_running():
		tween_camara.kill()

	var destino = PI if gravedad_invertida else 0.0
	tween_camara = create_tween()
	tween_camara.tween_property(camera, "rotation", destino, duracion).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func hacer_dash():
	puede_dash = false
	haciendo_dash = true
	velocity = Vector2(direccion * velocidad_dash, 0.0)

	await get_tree().create_timer(duracion_dash).timeout
	haciendo_dash = false

	await get_tree().create_timer(0.5).timeout
	puede_dash = true


func atacar():
	if hitbox == null or hitbox_shape == null:
		return

	puede_atacar = false

	# Busca la animación lateral y la de ataque hacia arriba dentro de Ataque
	var anim_lateral := ""
	var anim_arriba := ""
	if anim_ataque and anim_ataque.sprite_frames:
		for nombre in anim_ataque.sprite_frames.get_animation_names():
			var limpio = nombre.strip_edges().to_lower()
			if limpio == "ataque_arriba" or "arriba" in limpio:
				anim_arriba = nombre
			elif anim_lateral == "" and anim_ataque.sprite_frames.get_frame_count(nombre) > 0:
				anim_lateral = nombre
		if anim_lateral == "":
			anim_lateral = anim_ataque.animation

	var anim_a_reproducir := anim_lateral

	if Input.is_key_pressed(KEY_W):
		atacando_arriba = true
		hitbox.scale.x = 1
		hitbox.rotation = PI / 2.0 if gravedad_invertida else -PI / 2.0
		if anim_arriba != "":
			anim_a_reproducir = anim_arriba
	else:
		atacando_arriba = false
		hitbox.rotation = 0.0
		hitbox.scale.x = direccion

	hitbox_shape.disabled = false

	# Oculta el brazo quieto y reproduce la animación completa sin bucle
	if brazo_quieto:
		brazo_quieto.visible = false
	if anim_ataque:
		if anim_ataque.sprite_frames and anim_ataque.sprite_frames.has_animation(anim_a_reproducir):
			anim_ataque.sprite_frames.set_animation_loop(anim_a_reproducir, false)
			anim_ataque.animation = anim_a_reproducir
		anim_ataque.visible = true
		anim_ataque.frame = 0
		anim_ataque.play(anim_a_reproducir)

	# Mantiene el golpe activo durante tiempo_ataque
	await get_tree().create_timer(tiempo_ataque).timeout

	hitbox_shape.disabled = true
	hitbox.rotation = 0.0
	hitbox.scale.x = direccion
	atacando_arriba = false

	# Espera a que la animación llegue a su último fotograma antes de ocultarla
	if is_instance_valid(anim_ataque) and anim_ataque.is_playing():
		await anim_ataque.animation_finished

	if is_instance_valid(anim_ataque):
		anim_ataque.stop()
		anim_ataque.visible = false
	if is_instance_valid(brazo_quieto):
		brazo_quieto.visible = true

	await get_tree().create_timer(max(enfriamiento_ataque - tiempo_ataque, 0.0)).timeout
	puede_atacar = true


func _on_hitbox_area_entered(area):
	var entidad = area.get_parent()
	if entidad != null and entidad.has_method("recibir_dano"):
		entidad.recibir_dano(dano_ataque)

		golpes_actuales = min(golpes_actuales + 1, golpes_para_curar)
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


func recibir_dano(cantidad: int, origen: Vector2 = Vector2.INF, aplicar_retroceso: bool = true):
	if invulnerable:
		return

	vida_actual -= cantidad
	if hud:
		hud.actualizar_vidas(vida_actual, tiene_curacion_lista())

	if vida_actual <= 0:
		morir()
		return

	activar_invulnerabilidad()

	if aplicar_retroceso:
		var dir_empuje: float = 0.0
		if origen != Vector2.INF:
			dir_empuje = sign(global_position.x - origen.x)
		if dir_empuje == 0.0:
			dir_empuje = -direccion

		var impulso_y = abs(fuerza_retroceso_y)
		velocity.x = dir_empuje * abs(fuerza_retroceso_x)
		velocity.y = impulso_y if gravedad_invertida else -impulso_y
		tiempo_retroceso = duracion_retroceso
		aturdir(false)
	else:
		aturdir(true)


func caer_en_pinchos(dano: int = 1):
	recibir_dano(dano, Vector2.INF, false)
	if vida_actual > 0:
		tiempo_retroceso = 0.0
		velocity = Vector2.ZERO
		global_position = ultimo_suelo_seguro

		gravedad_invertida = ultima_gravedad_segura
		up_direction = Vector2.DOWN if gravedad_invertida else Vector2.UP
		puede_cambiar_gravedad = true
		girar_camara(0.25)

		aturdir(true)


func aturdir(frenar: bool = true):
	aturdido = true
	haciendo_dash = false
	if frenar:
		velocity = Vector2.ZERO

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
	get_tree().reload_current_scene.call_deferred()
