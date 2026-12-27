extends SceneTree
# Mide cuánta Mora se ve de verdad. Compara píxeles del cuadro real con los de Mora sola.
# Uso con pantalla: godot --rendering-method gl_compatibility -s qa/silueta.gd -- --perfil-vacio carpeta
const VIEWS=[
	["patio-ventana",Vector3(4.5,.055,4.),PI,.25,9.],["patio-alto",Vector3(4.5,.055,4.),PI,.5,11.],
	["patio-dormitorio",Vector3(-3.,.055,4.2),PI,.25,9.],["patio-escalera",Vector3(12.,.055,6.4),PI,.35,10.],
	["patio-cocina",Vector3(21.,.055,4.6),PI,.3,9.],["patio-lavadero",Vector3(-20.,.055,4.),PI,.25,9.],
	["tobogan-frente",Vector3(20.37,.055,6.6),0.,.45,11.],["tobogan-detras",Vector3(20.37,.055,12.6),PI,.4,10.],
	["hamaca",Vector3(16.4,.055,7.3),0.,.35,10.],["arbol",Vector3(12.8,.055,8.),0.,.5,10.],
	["dormitorio",Vector3(0.,.055,-4.),-.09,.51,10.4],["dormitorio-sur",Vector3(0.,.055,1.5),-.09,.4,10.4],
	["living",Vector3(12.,.055,-4.),1.4,.35,10.],["cocina",Vector3(24.,.055,-5.),-.09,.51,10.4],
	["cocina-lado",Vector3(27.,.055,-6.),PI/2,.3,9.],["bano",Vector3(-12.,.055,-6.),2.4,.45,9.],
	["mercado",Vector3(-8.,.055,48.),0.,.5,10.],["cafe",Vector3(15.6,.055,48.),0.,.45,10.],
	["plaza",Vector3(-7.,.055,21.6),0.,.45,10.],["barrio",Vector3(-4.,.055,79.),PI,.4,10.],
	["cafe-alto",Vector3(15.6,.055,48.),-.09,.55,11.],["barrio-alto",Vector3(-4.,.055,79.),-.09,.55,11.],
	["barrio-lado",Vector3(-4.,.055,80.),PI/2,.6,9.],["mercado-alto",Vector3(-14.,.055,50.),2.4,.6,12.]]
var g
var out
func _initialize():call_deferred("run")
func grab():
	# Solo se dibuja para capturar: si el juego sumara partículas de GPU, quitar este interruptor.
	RenderingServer.render_loop_enabled=true
	for i in 2:await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	RenderingServer.render_loop_enabled=false
	return img
func pink(img,step=2):
	var n=0
	for y in range(0,img.get_height(),step):
		for x in range(0,img.get_width(),step):
			var c=img.get_pixel(x,y)
			if c.r-c.g>.42 and c.b-c.g>.42:n+=1
	return n
func run():
	out=OS.get_cmdline_user_args()[1]
	root.size=Vector2i(900,640)
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.act("Inicio")
	g.hud.hide()
	g.hour=12.
	g.rain=false
	var flat=StandardMaterial3D.new()
	flat.albedo_color=Color(1,0,1)
	flat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	flat.disable_fog=true
	var worst=1.
	RenderingServer.render_loop_enabled=false
	# Tercer y cuarto argumento: parte y total, para repartir en procesos.
	var args=OS.get_cmdline_user_args()
	for index in VIEWS.size():
		if args.size()>3 and index%int(args[3])!=int(args[2]):continue
		var v=VIEWS[index]
		g.house.upper=false
		g.luma.position=Vector3(-28,.055,8)
		for j in 26:
			g.mora.position=v[1]
			g.mora.path.clear()
			g.center=v[1]+Vector3.UP*.8
			g.follow=false
			g.yaw=v[2]
			g.pitch=v[3]
			g.radius=v[4]
			g.next_cat=g.time+9.
			g._process(.05)
		(await grab()).save_png(out+"/"+v[0]+".png")
		var kept={}
		for m in g.mora.find_children("*","MeshInstance3D",true,false):
			kept[m]=m.material_override
			m.material_override=flat
		var seen=pink(await grab())
		var hidden=[]
		for m in g.find_children("*","GeometryInstance3D",true,false):
			if not g.mora.is_ancestor_of(m) and m.visible:
				hidden.append(m)
				m.hide()
		var whole=pink(await grab())
		for m in hidden:m.show()
		for m in kept:m.material_override=kept[m]
		var ratio=float(seen)/maxi(1,whole)
		worst=minf(worst,ratio)
		print("SILUETA %s %.2f"%[v[0],ratio])
	print("PEOR %.2f"%worst)
	for p in [g.sound.music,g.sound.fx,g.sound.weather]:p.stop()
	await create_timer(.5).timeout
	g.free()
	quit(0 if worst>=.8 else 1)
