extends SceneTree
# Captura los menús. Argumentos: carpeta, parte, total, "alto" o "ancho".
var g
func _initialize():call_deferred("run")
func pots(k):
	var a=g.vida.afternoon
	if a.d.recipe!="":a.cancel()
	g.vida.state.plate="guardado"
	g.vida.state.stock.append_array(a.missing(k))
	a.start(k)
func gesture(recipe,stage,amount):
	pots(recipe)
	var a=g.vida.afternoon
	a.d.stage=stage
	g.chef.open_step(a.RECIPES[recipe][1][stage],func():pass)
	for i in amount:g.chef.auto(.05);g.chef.beat(.05)
	g.chef.idle=0.
func scenes():
	var f=g.furniture
	return {
	"hud":func():pass,"rueda":func():g.act("Mora"),"casa":func():g.act("Casa"),"vista":func():g.act("Vista"),"clima":func():g.act("Clima"),
	"mapa":func():g.act("Mapa"),"mochila":func():
		g.vida.state.bag.assign(["Pera","Leche","Banana","Banana","Vestido","Pan","Queso","Jabón","Frutilla"]);g.vida.bag(),
	"heladera":func():g.vida.state.stock.assign(["Pera","Leche","Tomate","Huevo","Queso","Carne","Yogur"]);g.vida.fridge(),
	"recetario":func():g.vida.afternoon.book(),"receta":func():pots("Pizza de Mora"),
	"decorar":func():g.act("Decorar"),"mueble":func():f.begin(0);f.move(g.mora.position+Vector3(2,0,1)),
	"fijo":func():f.start_fixture("Sofá");f.command("Girar"),
	"pausa":func():g.vida.pause_game();paused=false,"hornallas":func():g.house.stove.panel(),
	"g_echar":func():gesture("Pizza de Mora",2,8),"g_mezclar":func():gesture("Pizza de Mora",3,12),"g_amasar":func():gesture("Pizza de Mora",4,9),
	"g_estirar":func():gesture("Pizza de Mora",6,7),"g_salsa":func():gesture("Pizza de Mora",7,18),"g_queso":func():gesture("Pizza de Mora",8,10),
	"g_horno":func():gesture("Pizza de Mora",10,8),"g_perilla":func():gesture("Pizza de Mora",13,9),"g_cortar":func():gesture("Pizza de Mora",15,3),
	"g_lavar":func():gesture("Licuado",1,5),"g_vuelta":func():gesture("Hamburguesa",3,8),"g_llevar":func():gesture("Hamburguesa",1,0),"g_fruta":func():gesture("Ensalada",1,2),"g_licuar":func():gesture("Licuado",7,9)}
func run():
	var args=OS.get_cmdline_user_args()
	root.size=Vector2i(440,900) if args[4]=="alto" else Vector2i(932,430)
	# Solo se dibuja para capturar: si el juego sumara partículas de GPU, quitar este interruptor.
	RenderingServer.render_loop_enabled=false
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	if int(args[2])==0:
		RenderingServer.render_loop_enabled=true
		for i in 4:await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/inicio_%s.png"%[args[1],args[4]])
		RenderingServer.render_loop_enabled=false
	g.set_process(false)
	g.act("Inicio")
	g.hour=11.
	var list=scenes()
	for i in list.size():
		if i%int(args[3])!=int(args[2]):continue
		var k=list.keys()[i]
		g.mora.position=Vector3(24,.055,-5) if k.begins_with("g_") or k in ["receta","recetario","hornallas"] else Vector3(1.,.055,-4)
		g.mora.path.clear()
		g.autofocus()
		for j in 12:g._process(.05)
		g.tips=0.
		g._process(.01)
		list[k].call()
		if g.sheet==null or g.furniture.preview:g._process(.01)
		await create_timer(.6).timeout
		RenderingServer.render_loop_enabled=true
		for j in 3:await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s_%s.png"%[args[1],k,args[4]])
		RenderingServer.render_loop_enabled=false
		if g.furniture.preview:g.furniture.command("Cancelar")
		if g.chef.active():g.chef.leave()
		if g.sheet:g.close_panel()
		g.tray.hide()
	quit()
