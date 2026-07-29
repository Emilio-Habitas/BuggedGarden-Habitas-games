extends TextureRect

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		_alternar_pausa()

func _on_boton_pausa_pressed():
	_alternar_pausa()

func _alternar_pausa():
	var pausado = !get_tree().paused
	get_tree().paused = pausado
	visible = pausado
