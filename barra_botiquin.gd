extends ProgressBar


func _ready():
	if not Global.is_connected("reserva_actualizada", _on_reserva_actualizada):
		Global.connect("reserva_actualizada", _on_reserva_actualizada)
	max_value = Global.MAX_RESERVA
	value = Global.vida_reserva
	actualizar_apariencia(Global.vida_reserva)

func _on_reserva_actualizada(nueva_reserva):
	value = nueva_reserva
	actualizar_apariencia(nueva_reserva)

func actualizar_apariencia(valor):
	var porcentaje = (valor / max_value) * 100
	if porcentaje >= 70:
		modulate = Color(0, 1, 0)
	elif porcentaje >= 30:
		modulate = Color(1, 1, 0)
	else:
		modulate = Color(1, 0.5, 0)
