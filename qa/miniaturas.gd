extends SceneTree
# Rehace arte/ropa: una miniatura de Mora con cada conjunto del vestidor.
# xvfb-run godot --rendering-driver opengl3 -s qa/miniaturas.gd -- --perfil-vacio
func _initialize():call_deferred("run")
func run():
	var g=load("res://principal.tscn").instantiate();root.add_child(g)
	await process_frame
	g.act("Inicio");g.set_process(false);g.hide();g.hud.hide()
	var w=SubViewport.new();w.own_world_3d=true;w.size=Vector2i(232,280);w.transparent_bg=true;w.msaa_3d=Viewport.MSAA_8X;w.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(w)
	var env=WorldEnvironment.new();env.environment=Environment.new();env.environment.background_mode=Environment.BG_CLEAR_COLOR
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.environment.ambient_light_color=Color("fff0f4");env.environment.ambient_light_energy=.5;w.add_child(env)
	var sun=DirectionalLight3D.new();sun.rotation_degrees=Vector3(-34,24,0);sun.light_energy=.55;w.add_child(sun)
	var cam=Camera3D.new();w.add_child(cam);cam.fov=24
	var m=load("res://amiga.gd").new();w.add_child(m);m.setup(g.home,false,Vector3.ZERO);m.rotation.y=.35
	for k in g.look.CONJUNTOS:
		g.look.build_outfit(m,{"kind":k,"primary":g.look.MUESTRA.get(k,[0,1])[0],"trim":g.look.MUESTRA.get(k,[0,1])[1],"bow":false,"glasses":false,"printed":false,"boots":false,"pack":k==0})
		m.tick(.05,1.,false);m.blink=3.;m.eyes.scale.y=1.
		m.acomodar(.05)
		var tall=k in [17,18]
		cam.position=Vector3(0,1.02 if tall else .95,5.35 if tall else 4.75);cam.look_at(Vector3(0,1.0 if tall else .92,0))
		for i in 4:await process_frame
		await RenderingServer.frame_post_draw
		w.get_texture().get_image().save_png("res://arte/ropa/%d.png"%k)
	quit()
