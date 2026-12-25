extends Node3D

func _ready() -> void:
	var packed: PackedScene = load("res://modelos/escena.glb")
	if packed == null:
		push_error("No se importó escena.glb")
		get_tree().quit(1)
		return
	var escena := packed.instantiate()
	escena.name = "Escena"
	_vertex_color(escena)
	add_child(escena)

	var mundo := WorldEnvironment.new()
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_COLOR
	ambiente.background_color = Color("#ffe6d6")
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color("#fff4ea")
	ambiente.ambient_light_energy = 1.05
	mundo.environment = ambiente
	add_child(mundo)

	var sol := DirectionalLight3D.new()
	sol.light_color = Color("#ffe3c6")
	sol.light_energy = 1.35
	sol.shadow_enabled = true
	sol.rotation_degrees = Vector3(-42, -28, 0)
	add_child(sol)

	var camara := Camera3D.new()
	camara.projection = Camera3D.PROJECTION_ORTHOGONAL
	camara.current = true
	add_child(camara)

	for i in 6:
		await RenderingServer.frame_post_draw

	camara.size = 6.13
	_encuadrar(camara, Vector3(0.15, 1.2, 0.15), -0.18, 0.39, 24.0)
	await _foto("res://capturas/godot-dormitorio.png")

	camara.size = 2.35
	_encuadrar(camara, Vector3(-0.35, 0.85, 0.95), -0.35, 0.28, 10.0)
	await _foto("res://capturas/godot-mora-luma.png")

	camara.size = 1.35
	_encuadrar(camara, Vector3(0.02, 1.22, 0.88), 0.25, 0.08, 6.0)
	await _foto("res://capturas/godot-cara-mora.png")

	get_tree().quit()

func _vertex_color(nodo: Node) -> void:
	if nodo is MeshInstance3D:
		var malla: Mesh = nodo.mesh
		if malla:
			for i in malla.get_surface_count():
				var material := malla.surface_get_material(i)
				if material is StandardMaterial3D:
					material.vertex_color_use_as_albedo = true
	for hijo in nodo.get_children():
		_vertex_color(hijo)

func _encuadrar(camara: Camera3D, centro: Vector3, angulo: float, inclinacion: float, distancia: float) -> void:
	var direccion := Vector3(
		sin(angulo) * cos(inclinacion),
		sin(inclinacion),
		cos(angulo) * cos(inclinacion)
	)
	camara.position = centro + direccion * distancia
	camara.look_at(centro, Vector3.UP)

func _foto(ruta: String) -> void:
	for i in 3:
		await RenderingServer.frame_post_draw
	var imagen := get_viewport().get_texture().get_image()
	var absoluta := ProjectSettings.globalize_path(ruta)
	DirAccess.make_dir_recursive_absolute(absoluta.get_base_dir())
	var error := imagen.save_png(absoluta)
	print("captura ", ruta, " ", error, " ", imagen.get_width(), "x", imagen.get_height())
