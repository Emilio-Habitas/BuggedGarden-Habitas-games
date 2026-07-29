extends Label

var puntos_mostrados:  float = 0.0
var puntos_objetivo:   int   = 0
var multiplicador:     float = 1.0
var tiempo_combo:      float = 0.0
var tiempo_max_combo:  float = 7.5

@onready var label_mult = $LabelMultiplicador

func _ready():
	Global.connect("puntos_actualizados",      _on_puntos_actualizados)
	Global.connect("multiplicador_actualizado", _on_multiplicador_actualizado)
	text = "0"

func _on_puntos_actualizados(nuevo_valor: int):
	puntos_objetivo = nuevo_valor

func _on_multiplicador_actualizado(nuevo_mult: float, t_max: float):
	multiplicador    = nuevo_mult
	tiempo_max_combo = t_max
	tiempo_combo     = t_max
	_actualizar_visual()

func _process(delta: float) -> void:
	if puntos_mostrados < puntos_objetivo:
		var velocidad = max(300.0, (puntos_objetivo - puntos_mostrados) * 5.0)
		puntos_mostrados = min(puntos_mostrados + velocidad * delta,
							   float(puntos_objetivo))
		text = str(int(puntos_mostrados))

	var hue: float
	if puntos_mostrados < 500:
		hue = 0.15
	elif puntos_mostrados < 2000:
		hue = lerp(0.15, 0.08, (puntos_mostrados - 500) / 1500.0)
	elif puntos_mostrados < 5000:
		hue = lerp(0.08, 0.0, (puntos_mostrados - 2000) / 3000.0)
	else:
		hue = lerp(0.0, 0.83, min((puntos_mostrados - 5000) / 5000.0, 1.0))
	add_theme_color_override("font_color", Color.from_hsv(hue, 0.9, 1.0))

	if multiplicador > 1.0:
		tiempo_combo = max(0.0, tiempo_combo - delta)
		_actualizar_visual()

func _actualizar_visual():
	if multiplicador <= 1.05:
		label_mult.visible = false
		return

	label_mult.visible = true

	label_mult.text = "x" + ("%.1f" % multiplicador)

	var hue = fmod((multiplicador - 1.0) * 0.08, 1.0)
	var color = Color.from_hsv(hue, 0.9, 1.0)
	label_mult.modulate = color

	var tamaño = int(clamp(28 + (multiplicador - 1.0) * 3.0, 28, 64))
	label_mult.add_theme_font_size_override("font_size", tamaño)

	var ratio = tiempo_combo / max(tiempo_max_combo, 0.01)
	if ratio < 0.25:
		var pulso = abs(sin(Time.get_ticks_msec() / 80.0))
		label_mult.modulate = color * (0.4 + pulso * 0.6)
