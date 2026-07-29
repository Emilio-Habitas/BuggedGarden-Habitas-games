extends Area2D

var vida_maxima = 500.0
var vida_actual = 500.0
var muerta = false
@onready var barra_vida = $ProgressBar
@onready var pantalla_game_over = get_node("/root/Node2D/CanvasLayer/PantallaGameOver")
@onready var musica_game_over = get_node("/root/Node2D/Area2D/MusicaGameOver")
@onready var boton_reintentar = get_node("/root/Node2D/CanvasLayer/PantallaGameOver/BotonReintentar")
@onready var referencia_flor = get_node("/root/Node2D/Area2D/FlorDorada")
@onready var musica_juego = find_child("MusicaJuego")
@onready var label_record = get_node("/root/Node2D/CanvasLayer/PantallaGameOver/LabelRecord")
@onready var marco_puntaje = get_node("/root/Node2D/CanvasLayer/MarcoPuntaje")
@onready var imagen_puntaje = get_node("/root/Node2D/CanvasLayer/ImagenPuntaje")
@onready var contador_puntos = get_node("/root/Node2D/CanvasLayer/Contadorpuntos")
@onready var boton_pausa = get_node("/root/Node2D/CanvasLayer/BotonPausa")

var bichos_atacando = []

func _ready():
	add_to_group("flor")
	vida_actual = vida_maxima
	barra_vida.max_value = vida_maxima
	barra_vida.value = vida_actual
	actualizar_interfaz_vida()
	_aplicar_cursor()
	musica_juego.play()

func _process(delta):
	Global.actualizar_combo(delta)
	if bichos_atacando.size() > 0:
		for bicho in bichos_atacando:
			vida_actual -= bicho.danio * delta
		barra_vida.value = vida_actual
		actualizar_interfaz_vida()
		if vida_actual <= 0:
			morir()

func morir():
	if muerta:
		return
	muerta = true
	musica_juego.stop()
	pantalla_game_over.visible = true
	imagen_puntaje.visible = false
	contador_puntos.visible = false
	marco_puntaje.visible = true
	boton_pausa.visible = false
	musica_game_over.play()
	Global.guardar_record(Global.puntos)
	_mostrar_resultado_record()
	await get_tree().create_timer(3).timeout
	boton_reintentar.visible = true
	boton_reintentar.mouse_filter = Control.MOUSE_FILTER_STOP

func _mostrar_resultado_record():
	var puntos_actuales = Global.puntos
	var record = Global.cargar_record()
	if puntos_actuales >= record and puntos_actuales > 0:
		label_record.text = "RECORD: " + str(puntos_actuales)
		label_record.modulate = Color(1.0, 0.85, 0.0)
		_animar_nuevo_record()
	else:
		label_record.text = "RECORD: " + str(record)
		label_record.modulate = Color(0.4, 0.9, 1.0)
	label_record.visible = true

func _animar_nuevo_record():
	var tween = create_tween().set_loops()
	tween.tween_property(label_record, "modulate", Color(1.0, 0.4, 0.0), 0.4)
	tween.tween_property(label_record, "modulate", Color(1.0, 0.85, 0.0), 0.4)
		
func _aplicar_cursor():
	var hoja = load("res://spritesheet_manos.png")
	var datos = {
		Global.Mano.NORMAL:     [422,  47,  152, 310, 31, 60],
		Global.Mano.ASISTENCIA: [422,  417, 152, 351, 32, 60],
		Global.Mano.FUERTE:     [1138, 417, 270, 351, 31, 60],
	}
	var d = datos[Global.mano_actual]
	var imagen_base = hoja.get_image()
	var recorte = imagen_base.get_region(Rect2(d[0], d[1], d[2], d[3]))
	recorte.resize(64, 64, Image.INTERPOLATE_NEAREST)
	var textura_cursor = ImageTexture.create_from_image(recorte)
	Input.set_custom_mouse_cursor(
		textura_cursor,
		Input.CURSOR_ARROW,
		Vector2(d[4], d[5])
	)

func _on_body_entered(area):
	if area.is_in_group("bichos"):
		if not area in bichos_atacando:
			bichos_atacando.append(area)

func _on_body_exited(area):
	if area in bichos_atacando:
		bichos_atacando.erase(area)

func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			usar_botiquin()

func usar_botiquin():
	if vida_actual < vida_maxima:
		var faltante = vida_maxima - vida_actual
		var salud_recuperada = Global.consumir_curacion(faltante)
		if salud_recuperada > 0:
			vida_actual += salud_recuperada
			actualizar_interfaz_vida()
			modulate = Color(0, 1, 0)
			await get_tree().create_timer(0.2).timeout
			modulate = Color(1, 1, 1)

func actualizar_interfaz_vida():
	if barra_vida:
		barra_vida.value = vida_actual
		var porc_vida = (vida_actual / vida_maxima) * 100

		if porc_vida > 50:
			barra_vida.modulate = Color(0, 1, 0)    
		elif porc_vida > 30:
			barra_vida.modulate = Color(1, 1, 0)   
		elif porc_vida > 15:
			barra_vida.modulate = Color(1 ,0.5, 0)   
		else:
			barra_vida.modulate = Color(1, 0, 0)   
			
		if referencia_flor:
			if porc_vida < 50 and porc_vida > 30:
				referencia_flor.modulate = Color(0.40, 0.4, 0.21)  
			elif porc_vida < 30 and porc_vida > 15:
				referencia_flor.modulate = Color(0.3, 0.3, 0.21) 
			elif porc_vida < 15:
				referencia_flor.modulate = Color(0.15, 0.15, 0.15)   
			else:
				referencia_flor.modulate = Color(1, 1, 1)


func _on_boton_reintentar_pressed() -> void:
	Global.reiniciar()
	musica_game_over.stop()
	get_tree().change_scene_to_file("res://menu.tscn")
	
