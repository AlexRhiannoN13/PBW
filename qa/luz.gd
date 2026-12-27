extends SceneTree
# Mide la exposición por ambiente: porcentaje de la imagen quemado y luz media.
# Uso con pantalla: godot --rendering-method gl_compatibility -s qa/luz.gd -- --perfil-vacio carpeta parte total
const SPOTS={"dormitorio":Vector3(0,.055,-5),"living":Vector3(12,.055,-5),"cocina":Vector3(24,.055,-6),"bano":Vector3(-12,.055,-6),"lavadero":Vector3(-24,.055,-6),"patio":Vector3(5,.055,8),"mercado":Vector3(-8,.055,48),"cafe":Vector3(15.6,.055,48),"barrio":Vector3(-4,.055,79)}
const MOMENTS=[[9.,false],[13.,false],[13.,true],[20.,true]]
var g
func _initialize():call_deferred("run")
func shot():
	# Solo se dibuja para capturar: si el juego sumara partículas de GPU, quitar este interruptor.
	RenderingServer.render_loop_enabled=true
	for i in 2:await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	RenderingServer.render_loop_enabled=false
	return img
func run():
	var args=OS.get_cmdline_user_args()
	var variant=args[4] if args.size()>4 else ""
	RenderingServer.render_loop_enabled=false
	root.size=Vector2i(640,480)
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.act("Inicio")
	g.hud.hide()
	var bad=0
	for i in SPOTS.size():
		if i%int(args[3])!=int(args[2]):continue
		var k=SPOTS.keys()[i]
		for m in MOMENTS:
			for j in 22:
				g.hour=m[0]
				g.lamp=m[1]
				g.rain=false
				g.mora.position=SPOTS[k]
				g.mora.path.clear()
				g.center=SPOTS[k]+Vector3.UP*.8
				g.follow=false
				g.yaw=-.09
				g.pitch=.55
				g.radius=11.
				g.next_cat=g.time+9.
				g._process(.05)
			if "s" in variant:g.home.sun.light_energy=0.
			if "a" in variant:g.home.mood.ambient_light_energy=0.
			if "o" in variant:
				for l in g.world.lamps:l.light_energy=0.
			if "r" in variant:g.home.mood.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
			var img=await shot()
			if variant=="":img.save_png("%s/%s_%d_%s.png"%[args[1],k,m[0],"luz" if m[1] else "sin"])
			var burnt=0
			var total=0
			var sum=0.
			for y in range(0,480,3):
				for x in range(0,640,3):
					var c=img.get_pixel(x,y)
					total+=1
					sum+=c.get_luminance()
					if minf(c.r,minf(c.g,c.b))>.97:burnt+=1
			var pct=100.*burnt/total
			if pct>3.:bad+=1
			print("LUZ %s %s %d %s quemado %.1f media %.2f"%[variant,k,m[0],"luz" if m[1] else "sin",pct,sum/total])
	for p in [g.sound.music,g.sound.fx,g.sound.weather]:p.stop()
	await create_timer(.3).timeout
	g.free()
	quit(1 if bad else 0)
