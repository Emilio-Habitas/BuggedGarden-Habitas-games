extends Control

@onready var musica = $MusicaMenu
@onready var Imagen_seleccionar_dificultad = $SeleccionarDificultad
@onready var jugar = $Jugar
@onready var salir = $Salir
@onready var boton_seleccionar_dificultad = $BotonSeleccionarDificultad
@onready var facil = $Facil
@onready var normal = $Normal
@onready var dificil = $Dificil
@onready var pesadilla = $Pesadilla
@onready var panel_creditos = $PanelCreditos
@export var bicho_rojo: PackedScene
@export var bicho_blanco: PackedScene
@export var escarabajo: PackedScene
func _ready():
	_spawnear_bichos_decorativos()
	musica.play()
	facil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	normal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dificil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pesadilla.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _spawnear_bichos_decorativos():
	var escenas = [bicho_rojo, bicho_blanco, escarabajo,
				   bicho_rojo, bicho_blanco]
	var cantidad = randi_range(1, 5)

	for i in range(cantidad):
		var escena = escenas.pick_random()
		var bicho = escena.instantiate()

		var pos = Vector2(
			randf_range(30, 618),
			randf_range(290, 350)
		)
		
		bicho.global_position = pos
		bicho.velocidad = 0.0
		bicho.puntos_al_morir = 0
		bicho.objetivo_pos = pos
		add_child(bicho)
		bicho.z_index = 10
		var area = bicho.get_node("Area2D")
		area.input_pickable = true

func _on_jugar_pressed() -> void:
	get_tree().change_scene_to_file("res://seleccion_mano.tscn")
	musica.stop()
	
func _on_salir_pressed() -> void:
	get_tree().quit()


func _on_boton_seleccionar_dificultad_pressed() -> void:
	Imagen_seleccionar_dificultad.visible = true
	jugar.visible = false
	salir.visible = false
	boton_seleccionar_dificultad.visible = false
	facil.visible = true
	normal.visible = true
	dificil.visible = true
	pesadilla.visible = true
	facil.mouse_filter = Control.MOUSE_FILTER_STOP
	normal.mouse_filter = Control.MOUSE_FILTER_STOP
	dificil.mouse_filter = Control.MOUSE_FILTER_STOP
	pesadilla.mouse_filter = Control.MOUSE_FILTER_STOP
func _on_facil_pressed() -> void:
	Global.dificultad_actual = Global.Dificultad.FACIL
	_ocultar_botones_dificultad()

func _on_normal_pressed() -> void:
	Global.dificultad_actual = Global.Dificultad.NORMAL
	_ocultar_botones_dificultad()

func _on_dificil_pressed() -> void:
	Global.dificultad_actual = Global.Dificultad.DIFICIL
	_ocultar_botones_dificultad()

func _on_pesadilla_pressed() -> void:
	Global.dificultad_actual = Global.Dificultad.PESADILLA
	_ocultar_botones_dificultad()

func _ocultar_botones_dificultad() -> void:
	Imagen_seleccionar_dificultad.visible = false
	jugar.visible = true
	salir.visible = true
	boton_seleccionar_dificultad.visible = true
	facil.visible = false
	normal.visible = false
	dificil.visible = false
	pesadilla.visible = false
	facil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	normal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dificil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pesadilla.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _on_boton_creditos_pressed() -> void:
	panel_creditos.visible = true

func _on_boton_cerrar_creditos_pressed() -> void:
	panel_creditos.visible = false
