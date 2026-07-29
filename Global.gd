extends Node

var puntos = 0
var vida_reserva = 0.0
const MAX_RESERVA = 200.0
var PUNTOS_PARA_1_HP = 3
const RUTA_RECORD = "user://record.dat"

signal puntos_actualizados(nuevo_valor)
signal reserva_actualizada(nueva_reserva)

const SONIDO_GOLPE = preload("res://sonido_golpe.mp3")
const GOLPE_POOL_SIZE = 6
var _golpe_players: Array[AudioStreamPlayer] = []
var _golpe_indice = 0

func _ready():
	for i in GOLPE_POOL_SIZE:
		var player = AudioStreamPlayer.new()
		player.stream = SONIDO_GOLPE
		player.volume_db = -8.0
		add_child(player)
		_golpe_players.append(player)

func sonar_golpe():
	var player = _golpe_players[_golpe_indice]
	_golpe_indice = (_golpe_indice + 1) % GOLPE_POOL_SIZE
	player.pitch_scale = randf_range(0.92, 1.08)
	player.play()


enum Dificultad { FACIL, NORMAL, DIFICIL, PESADILLA }
var dificultad_actual = Dificultad.NORMAL

const CONFIG_DIFICULTAD = {
	Dificultad.FACIL: {
		"tiempo_inicial": 3.2,
		"reduccion": 0.05,
		"tiempo_minimo": 1.0,
		"multiplicador_vida":   0.85,
		"multiplicador_danio":  0.85,
		"prob_rojo":     60,
		"prob_blanco":   35,
		"prob_escarabajo": 5,
		"prob_mutante":   0,
		"prob_feroz_inicial": 0.03,
		"prob_feroz_max":     1.0,
	},
	Dificultad.NORMAL: {
		"tiempo_inicial": 3.0,
		"reduccion": 0.1,
		"tiempo_minimo": 0.8,
		"multiplicador_vida":   1.0,
		"multiplicador_danio":  1.0,
		"prob_rojo":     50,
		"prob_blanco":   35,
		"prob_escarabajo": 13,
		"prob_mutante":   2,
		"prob_feroz_inicial": 0.05,
		"prob_feroz_max":     1.0,
	},
	Dificultad.DIFICIL: {
		"tiempo_inicial": 2.5,
		"reduccion": 0.1,
		"tiempo_minimo": 0.75,
		"multiplicador_vida":   1.4,
		"multiplicador_danio":  1.4,
		"prob_rojo":     35,
		"prob_blanco":   30,
		"prob_escarabajo": 27,
		"prob_mutante":   8,
		"prob_feroz_inicial": 0.06,
		"prob_feroz_max":     1.0,
	},
	Dificultad.PESADILLA: {
		"tiempo_inicial": 2.2,
		"reduccion": 0.10,
		"tiempo_minimo": 0.75,
		"multiplicador_vida":   1.5,
		"multiplicador_danio":  1.6,
		"prob_rojo":     15,
		"prob_blanco":   20,
		"prob_escarabajo": 40,
		"prob_mutante":   25,
		"prob_feroz_inicial": 0.08,
		"prob_feroz_max":     1.0,
	}
}

const PERFILES_FEROZ = [
	{"mult_velocidad": 2.0,  "mult_vida": 1.0,  "mult_danio": 1.0,  "peso": 30},
	{"mult_velocidad": 1.0,  "mult_vida": 1.5,  "mult_danio": 1.0,  "peso": 30},
	{"mult_velocidad": 1.0,  "mult_vida": 1.0,  "mult_danio": 1.5,  "peso": 30},
	{"mult_velocidad": 1.6,  "mult_vida": 1.3,  "mult_danio": 1.25, "peso": 10},
]
const MULT_PUNTOS_FEROZ = 1.25

func elegir_perfil_feroz() -> Dictionary:
	var roll = randi_range(1, 100)
	var acum = 0
	for perfil in PERFILES_FEROZ:
		acum += perfil["peso"]
		if roll <= acum:
			return perfil
	return PERFILES_FEROZ[-1]

func get_config() -> Dictionary:
	return CONFIG_DIFICULTAD[dificultad_actual]

enum Mano { ASISTENCIA, NORMAL, FUERTE }
var mano_actual = Mano.NORMAL

const CONFIG_MANOS = {
	Mano.ASISTENCIA: {
		"nombre":          "Mano de Asistencia",
		"danio_manotazo":  15.0,
		"mult_puntos":     0.50,
		"cooldown":        0.0,
		"radio_extra":     20.0,
		"descripcion":     "Mas area, mas daño. Pero ganas menos puntos.",
	},
	Mano.NORMAL: {
		"nombre":          "Mano Normal",
		"danio_manotazo":  12.0,
		"mult_puntos":     1.0,
		"cooldown":        0.0,
		"radio_extra":     5.0,
		"descripcion":     "Equilibrada. Sin ventajas ni desventajas.",
	},
	Mano.FUERTE: {
		"nombre":          "Mano Fuerte",
		"danio_manotazo":  36.0,
		"mult_puntos":     1.0,
		"cooldown":        0.6,
		"radio_extra":     15.0,
		"descripcion":     "Mas daño pero con pausa entre golpes.",
	},
}

func get_mano() -> Dictionary:
	return CONFIG_MANOS[mano_actual]

func consumir_curacion(cantidad_pedida):
	var curacion_real = min(cantidad_pedida, vida_reserva)
	vida_reserva -= curacion_real
	emit_signal("reserva_actualizada", vida_reserva)
	return curacion_real
	
var multiplicador: float = 1.0
var tiempo_combo: float  = 0.0
var tiempo_max_combo: float = 7.5

signal multiplicador_actualizado(nuevo_mult, tiempo_max)

func sumar_puntos(cantidad):
	multiplicador    += 0.1
	tiempo_max_combo  = max(1.0, 7.5 - (multiplicador - 1.0) * 0.4)
	tiempo_combo      = tiempo_max_combo

	var puntos_finales = int(cantidad * multiplicador)
	puntos += puntos_finales

	var vida_ganada = puntos_finales / float(PUNTOS_PARA_1_HP)
	vida_reserva = min(vida_reserva + vida_ganada, MAX_RESERVA)

	emit_signal("puntos_actualizados", puntos)
	emit_signal("reserva_actualizada", vida_reserva)
	emit_signal("multiplicador_actualizado", multiplicador, tiempo_max_combo)
	PUNTOS_PARA_1_HP = randi_range(2, 5)

func actualizar_combo(delta: float):
	if multiplicador <= 1.0:
		return
	tiempo_combo -= delta
	if tiempo_combo <= 0:
		multiplicador    = 1.0
		tiempo_combo     = 0.0
		tiempo_max_combo = 7.5
		emit_signal("multiplicador_actualizado", multiplicador, tiempo_max_combo)

func guardar_record(puntaje: int) -> void:
	var record_actual = cargar_record()
	if puntaje > record_actual:
		var archivo = FileAccess.open(RUTA_RECORD, FileAccess.WRITE)
		if archivo:
			archivo.store_32(puntaje)
			archivo.close()

func cargar_record() -> int:
	if not FileAccess.file_exists(RUTA_RECORD):
		return 0
	var archivo = FileAccess.open(RUTA_RECORD, FileAccess.READ)
	if archivo:
		var valor = archivo.get_32()
		archivo.close()
		return valor
	return 0

func reiniciar():
	puntos           = 0
	vida_reserva     = 0
	multiplicador    = 1.0
	tiempo_combo     = 0.0
	tiempo_max_combo = 7.5
	PUNTOS_PARA_1_HP = 3
	emit_signal("puntos_actualizados", puntos)
	emit_signal("reserva_actualizada", vida_reserva)
	emit_signal("multiplicador_actualizado", 1.0, 7.5)
