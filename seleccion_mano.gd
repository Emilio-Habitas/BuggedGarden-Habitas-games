extends Control

@onready var descripcion = $DescripcionLabel
@onready var btn_asistencia = $BtnAsistencia
@onready var btn_normal     = $BtnNormal
@onready var btn_fuerte     = $BtnFuerte

func _ready():
	btn_asistencia.mouse_entered.connect(_on_hover.bind(Global.Mano.ASISTENCIA))
	btn_normal.mouse_entered.connect(_on_hover.bind(Global.Mano.NORMAL))
	btn_fuerte.mouse_entered.connect(_on_hover.bind(Global.Mano.FUERTE))

func _on_hover(mano):
	var info = Global.CONFIG_MANOS[mano]
	descripcion.text = info["descripcion"]

func _on_btn_asistencia_pressed():
	Global.mano_actual = Global.Mano.ASISTENCIA
	get_tree().change_scene_to_file("res://garden.tscn")

func _on_btn_normal_pressed():
	Global.mano_actual = Global.Mano.NORMAL
	get_tree().change_scene_to_file("res://garden.tscn")

func _on_btn_fuerte_pressed():
	Global.mano_actual = Global.Mano.FUERTE
	get_tree().change_scene_to_file("res://garden.tscn")
