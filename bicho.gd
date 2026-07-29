extends CharacterBody2D

var velocidad: float = 140.0
@export var danio = 10.0
@export var vida_bicho: int = 30
var danio_manotazo = 12.0
@export var puntos_al_morir = 15
var cooldown_activo = false
var objetivo_pos: Vector2 = Vector2.ZERO

func _ready():
	vida_bicho = randi_range(20, 48)
	add_to_group("bichos")
	objetivo_pos = Vector2(180, 280)
	var mano = Global.get_mano()
	if mano["radio_extra"] > 0:
		var collision = $Area2D/CollisionShape2D
		collision.shape = collision.shape.duplicate()
		var shape = collision.shape
		if shape is RectangleShape2D:
			shape.size += Vector2(mano["radio_extra"] * 2, mano["radio_extra"] * 2)

func _physics_process(_delta: float) -> void:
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
	_explotar_particulas(Color(0.9, 0.15, 0.15))
	queue_free()

func _explotar_particulas(color: Color):
	var mat = ParticleProcessMaterial.new()
	mat.particle_flag_disable_z = true
	mat.direction = Vector3(0, 0, 0)
	mat.spread = 180.0
	mat.initial_velocity_min = 50.0
	mat.initial_velocity_max = 130.0
	mat.gravity = Vector3(0, 120, 0)
	mat.scale_min = 2.0
	mat.scale_max = 5.0
	mat.color = color
	var p = GPUParticles2D.new()
	p.process_material = mat
	p.amount = 12
	p.lifetime = 0.45
	p.one_shot = true
	p.explosiveness = 1.0
	p.emitting = true
	get_tree().current_scene.add_child(p)
	p.global_position = $Area2D/CollisionShape2D.global_position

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
