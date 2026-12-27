extends SceneTree
# Estudio neutro sobre fondo gris: muestra un modelo solo, desde varios lados.
# Uso: godot -s qa/estudio_3d.gd -- <salida.png> mora | persona:<nombre> | casa:<n> | negocio:<nombre>
class Taller:
	extends "res://taller.gd"
	func _ready():pass
func _initialize():call_deferred("run")
func run():
	var a=OS.get_cmdline_user_args()
	var what=a[1]
	root.size=Vector2i(1500,760)
	root.msaa_3d=Viewport.MSAA_4X
	var world=Node3D.new()
	root.add_child(world)
	var env=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("8e9096")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("fff0f4")
	env.environment.ambient_light_energy=.42
	world.add_child(env)
	var sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-38,28,0)
	sun.light_energy=.6
	sun.shadow_enabled=true
	world.add_child(sun)
	var cam=Camera3D.new()
	world.add_child(cam)
	cam.fov=26
	var gap=1.7
	var aim=Vector3(0,.78,0)
	var far=5.4
	if what=="mora":
		for i in 3:
			var n=Node3D.new()
			world.add_child(n)
			var root_now=load("res://modelos/mora.glb").instantiate().get_child(0)
			root_now.get_parent().remove_child(root_now)
			n.add_child(root_now)
			root_now.transform=Transform3D.IDENTITY
			var body=root_now.get_node("Cadera")
			load("res://mora.gd").armar(body)
			n.position.x=(i-1)*gap
			n.rotation.y=[.0,-.75,PI-.4][i]
	elif what.begins_with("persona:"):
		var names=what.trim_prefix("persona:").split(",")
		for i in names.size():
			var n=Node3D.new()
			world.add_child(n)
			load("res://figura.gd").armar(n,names[i])
			n.position.x=(i-(names.size()-1)*.5)*1.05
			n.rotation.y=.12*(names.size()*.5-i)
		far=1.45*names.size()+1.6
	elif what.begins_with("importada:"):
		var n=Node3D.new()
		world.add_child(n)
		for part in load("res://importada.gd").PARTES:
			if part!="hoja":load("res://importada.gd").pieza(what.split(":")[1],part,n)
		aim=Vector3(0,2.9,0)
		far=32.
		if a.size()>2:n.rotation.y=float(a[2])
	elif what.begins_with("glb:"):
		# glb:<archivo>[:pieza,pieza] muestra un modelo importado, sin las piezas nombradas.
		var bits=what.split(":")
		var n=load("res://modelos/"+bits[1]+".glb").instantiate()
		world.add_child(n)
		if bits.size()>2:
			for c in n.get_children():
				for k in bits[2].split(","):
					if String(c.name).contains(k):c.hide()
		aim=Vector3(0,2.6,0)
		far=27.
		if a.size()>2:n.rotation.y=float(a[2])
		if a.size()>3:cam.position.y=float(a[3])
	else:
		var kit=load("res://viviendas.gd")
		var kind=what.split(":")[1]
		var n=Node3D.new()
		world.add_child(n)
		kit.muestra(n,kind)
		n.rotation.y=PI
		aim=Vector3(0,3.4,0)
		far=27. if what.begins_with("casa") else 30.
		if a.size()>2:n.rotation.y=PI+float(a[2])
	cam.position=aim+Vector3(0,cam.position.y if cam.position.y>0. else far*.13,far)
	cam.look_at(aim)
	for i in 6:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(a[0])
	quit()
