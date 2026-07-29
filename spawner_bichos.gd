extends Node2D

@export var bicho_rojo:          PackedScene
@export var bicho_blanco:        PackedScene
@export var escarabajo:          PackedScene
@export var escarabajo_mutante:  PackedScene

var tiempo_actual: float
var tiempo_inicial: float
var tiempo_minimo: float
var reduccion: float

const MARGEN := 50.0
const ESCALA_MIN := 0.75
const ESCALA_MAX := 1.3
const PROB_TAMANO_ALEATORIO := 0.35

@onready var timer_spawn = $TimerSpawn

func _ready() -> void:
	var config = Global.get_config()
	tiempo_inicial = config["tiempo_inicial"]
	tiempo_actual  = tiempo_inicial
	tiempo_minimo  = config["tiempo_minimo"]
	reduccion      = config["reduccion"]
	timer_spawn.wait_time = tiempo_actual
	timer_spawn.start()

func _on_timer_spawn_timeout() -> void:
	_spawnear_bicho()
	tiempo_actual = max(tiempo_actual - reduccion, tiempo_minimo)
	timer_spawn.wait_time = tiempo_actual
	timer_spawn.start()

func _elegir_escena() -> PackedScene:
	var config = Global.get_config()
	var roll   = randi_range(1, 100)
	var acum   = 0

	acum += config["prob_rojo"]
	if roll <= acum:
		return bicho_rojo

	acum += config["prob_blanco"]
	if roll <= acum:
		return bicho_blanco

	acum += config["prob_escarabajo"]
	if roll <= acum:
		return escarabajo

	return escarabajo_mutante

func _spawnear_bicho() -> void:
	var escena     = _elegir_escena()
	var nuevo_bicho = escena.instantiate()
	nuevo_bicho.global_position = _posicion_aleatoria_borde()

	var config = Global.get_config()
	nuevo_bicho.vida_bicho      = int(nuevo_bicho.vida_bicho * config["multiplicador_vida"])
	nuevo_bicho.danio           = nuevo_bicho.danio * config["multiplicador_danio"]

	if randf() < _prob_feroz_actual(config):
		_volver_feroz(nuevo_bicho)

	if randf() < PROB_TAMANO_ALEATORIO:
		var escala = randf_range(ESCALA_MIN, ESCALA_MAX)
		nuevo_bicho.scale = Vector2(escala, escala)

	get_tree().current_scene.add_child(nuevo_bicho)

func _prob_feroz_actual(config: Dictionary) -> float:
	var progreso = 0.0
	if tiempo_inicial > tiempo_minimo:
		progreso = (tiempo_inicial - tiempo_actual) / (tiempo_inicial - tiempo_minimo)
	progreso = clamp(progreso, 0.0, 1.0)
	return lerp(config["prob_feroz_inicial"], config["prob_feroz_max"], progreso)

func _volver_feroz(bicho: CharacterBody2D) -> void:
	var perfil = Global.elegir_perfil_feroz()
	bicho.velocidad         *= perfil["mult_velocidad"]
	bicho.vida_bicho          = int(bicho.vida_bicho * perfil["mult_vida"])
	bicho.danio              *= perfil["mult_danio"]
	bicho.puntos_al_morir     = int(bicho.puntos_al_morir * Global.MULT_PUNTOS_FEROZ)
	_agregar_aura_feroz(bicho)

func _agregar_aura_feroz(bicho: CharacterBody2D) -> void:
	var radio = bicho.get_node("CollisionShape2D").shape.size.length() * 0.5

	var mat = ParticleProcessMaterial.new()
	mat.particle_flag_disable_z = true
	mat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	mat.emission_ring_radius = radio
	mat.emission_ring_inner_radius = radio * 0.85
	mat.emission_ring_height = 0.0
	mat.emission_ring_axis = Vector3(0, 0, 1)
	mat.direction = Vector3(0, 0, 0)
	mat.spread = 180.0
	mat.initial_velocity_min = 0.0
	mat.initial_velocity_max = 0.0
	mat.gravity = Vector3(0, 0, 0)
	mat.scale_min = 2.0
	mat.scale_max = 4.0
	mat.color = Color(0, 0, 0, 0.8)

	var aura = GPUParticles2D.new()
	aura.process_material = mat
	aura.amount = 18
	aura.lifetime = 0.9
	aura.preprocess = 0.9
	aura.emitting = true
	bicho.add_child(aura)
	aura.position = bicho.get_node("CollisionShape2D").position

func _posicion_aleatoria_borde() -> Vector2:
	var pantalla := get_viewport_rect().size
	var pos      := Vector2.ZERO
	match randi() % 4:
		0: pos = Vector2(randf_range(0, pantalla.x), -MARGEN)
		1: pos = Vector2(randf_range(0, pantalla.x), pantalla.y + MARGEN)
		2: pos = Vector2(-MARGEN, randf_range(0, pantalla.y))
		3: pos = Vector2(pantalla.x + MARGEN, randf_range(0, pantalla.y))
	return pos
