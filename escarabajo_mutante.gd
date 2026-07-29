extends CharacterBody2D

var velocidad: float = 90.0
@export var danio = 25.0
@export var vida_bicho: int = 160
var danio_manotazo = 12.0
@export var puntos_al_morir = 250
const RADIO_EXPLOSION = 200.0
const DANIO_EXPLOSION  = 50.0
var cooldown_activo = false
@onready var Imagen = find_child("Sprite2D")
var objetivo_pos: Vector2 = Vector2.ZERO

func _ready():
	vida_bicho = randi_range(130, 190)
	add_to_group("bichos")
	objetivo_pos = Vector2(180, 280)
	var mano = Global.get_mano()
	if mano["radio_extra"] > 0:
		var collision = $Area2D/CollisionShape2D
		collision.shape = collision.shape.duplicate()
		var shape = collision.shape
		if shape is RectangleShape2D:
			shape.size += Vector2(mano["radio_extra"] * 2, mano["radio_extra"] * 2)

func _physics_process(_delta):
	var direccion = (objetivo_pos - global_position).normalized()
	velocity = direccion * velocidad
	move_and_slide()

	var hacia = objetivo_pos - global_position
	if abs(hacia.x) > 15:
		$Sprite2D.flip_h = direccion.x > 0
	else:
		$Sprite2D.flip_h = false

func recibir_danio(cantidad):
	vida_bicho -= cantidad
	modulate = Color(1, 0, 0)
	await get_tree().create_timer(0.1).timeout
	modulate = Color(1, 1, 1)
	if vida_bicho <= 0:
		morir()

func morir():
	var mano = Global.get_mano()
	var puntos_finales = puntos_al_morir * mano["mult_puntos"]
	Global.sumar_puntos(puntos_finales)
	_explotar()
	var particulas = find_child("GPUParticles2D")
	particulas.emitting = true
	danio = 0
	Imagen.visible = false
	await get_tree().create_timer(particulas.lifetime + 0.2).timeout
	particulas.queue_free()
	queue_free()

func _explotar():
	var bichos = get_tree().get_nodes_in_group("bichos")
	for bicho in bichos:
		if bicho == self:
			continue
		var distancia = global_position.distance_to(bicho.global_position)
		if distancia <= RADIO_EXPLOSION:
			bicho.recibir_danio(DANIO_EXPLOSION)

func _on_area_2d_input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var mano = Global.get_mano()
			if cooldown_activo:
				return
			Global.sonar_golpe()
			recibir_danio(mano["danio_manotazo"])
			if mano["cooldown"] > 0:
				cooldown_activo = true
				await get_tree().create_timer(mano["cooldown"]).timeout
				cooldown_activo = false
