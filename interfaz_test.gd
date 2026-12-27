extends SceneTree
# Todo signo escrito en el juego tiene dibujo propio, los menús entran en la pantalla
# parada y acostada, y girar el teléfono con un menú abierto no lo pierde.
var g
func _initialize():call_deferred("run")
func check(ok,text):
	if ok:return
	print("FALLA ",text)
	quit(1)
func inside(what):
	var screen=Rect2(Vector2.ZERO,g.hud.size).grow(1.)
	var list=[]
	for b in g.sheet.find_children("*","Button",true,false):
		if not b.is_visible_in_tree():continue
		var r=b.get_global_rect()
		check(screen.encloses(r),"%s: %s fuera de pantalla %s"%[what,b.text if b.text!="" else b.tooltip_text,r])
		check(minf(r.size.x,r.size.y)>=54.,"%s: %s muy chico para un dedo %s"%[what,b.text,r.size])
		for other in list:
			# Los bordes pueden rozarse, pero un botón no tapa a otro.
			var both=r.intersection(other[1])
			check(both.size.x<16. or both.size.y<16.,"%s: %s pisa a %s"%[what,b.text if b.text!="" else b.tooltip_text,other[0]])
		list.append([b.text if b.text!="" else b.tooltip_text,r])
	check(list.size()>0,what+" sin botones")
func resize(tall):
	root.size=Vector2i(390,844) if tall else Vector2i(844,390)
	for i in 4:await process_frame
func run():
	create_timer(100).timeout.connect(quit.bind(1))
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.act("Inicio")
	var font=ThemeDB.fallback_font
	check(font==g.face.letter,"no se usa la tipografía del juego")
	var chars=""
	for part in [font.base_font]+font.fallbacks:chars+=part.get_supported_chars()
	var known={}
	for i in chars.length():known[chars.unicode_at(i)]=true
	for f in DirAccess.get_files_at("res://"):
		if not f.ends_with(".gd"):continue
		var t=FileAccess.get_file_as_string("res://"+f)
		for i in t.length():
			var c=t.unicode_at(i)
			if c>126 and not known.has(c):check(false,"signo sin dibujo en la web: "+char(c)+" en "+f)
	var v=g.vida
	var a=v.afternoon
	var menus={"mapa":v.mapa,"mochila":v.bag,"heladera":v.fridge,"recetario":a.book,"receta":func():a.detail("Pizza de Mora"),"hornallas":g.house.stove.panel,"decorar":g.furniture.catalog,"receta en curso":func():
			a.d.recipe="Pizza de Mora";a.d.stage=3;a.detail("Pizza de Mora");a.d.recipe="",
		"rueda":func():g.rueda.g=g;g.rueda.abrir(),"cocina":g.furniture.fixtures}
	for tall in [true,false]:
		await resize(tall)
		for k in menus:
			v.state.bag.assign(["Pera","Leche","Banana","Banana","Pan","Queso","Jabón","Frutilla","Vestido"])
			v.state.stock.assign(["Pera","Leche","Tomate","Huevo","Queso","Carne","Yogur","Harina"])
			menus[k].call()
			for i in 4:await process_frame
			await create_timer(.3).timeout
			inside(k+(" parado" if tall else " acostado"))
			g.close_panel()
	for k in ["rueda","mapa","mochila","decorar","recetario"]:
		await resize(true)
		menus[k].call()
		await resize(false)
		await create_timer(.3).timeout
		check(g.sheet!=null,"girar pierde "+k)
		if g.sheet:
			inside(k+" girado")
			g.close_panel()
	g.set_process(false)
	print("INTERFAZ OK")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.4).timeout
	g.free()
	quit()
