extends SceneTree
# Cocina todas las recetas con toques reales: el evento entra por la ventana,
# igual que un dedo, y cada paso tiene que completarse sólo por el gesto.
var g
func _initialize():call_deferred("run")
func check(ok,text):
	if ok:return
	print("FALLA ",text)
	quit(1)
func touch(p,down):
	var e=InputEventScreenTouch.new()
	e.position=g.chef.center+p*g.chef.unit
	e.pressed=down
	root.push_input(e,true)
func slide(a,b):
	var e=InputEventScreenDrag.new()
	e.position=g.chef.center+b*g.chef.unit
	e.relative=(b-a)*g.chef.unit
	root.push_input(e,true)
func line(points):
	touch(points[0],true)
	for i in range(1,points.size()):
		for j in 6:slide(points[i-1].lerp(points[i],j/6.),points[i-1].lerp(points[i],(j+1)/6.))
	touch(points[-1],false)
func gesture(round):
	var c=g.chef
	match c.info.g:
		"echar","llevar":
			for t in c.things:
				if not t["in"]:
					# Alterna las dos formas válidas: arrastrar o sólo tocar.
					if round%2:line([t.p,c.goal_point()])
					else:touch(t.p,true);touch(t.p,false)
		"revolver","perilla":
			var ring=[]
			for i in 34:ring.append(Vector2.from_angle(TAU*i/16.)*30.)
			line(ring)
		"amasar":touch(Vector2(0,10),true);touch(Vector2(0,10),false)
		"estirar":line([Vector2(-40,0),Vector2(40,0),Vector2(-40,0)])
		"pintar","frotar":
			for m in c.marks.duplicate():
				if not m.ok:line([m.p-Vector2(3,0),m.p+Vector2(3,0)])
		"espolvorear":
			for i in 4:
				var p=Vector2.from_angle((c.marks.size()+i)*2.4)*(8.+(c.marks.size()%14)*3.3)
				touch(p,true);touch(p,false)
		"cortar":
			for m in c.marks:line([m.p+Vector2(0,-50),m.p+Vector2(0,50)])
		"voltear":line([Vector2(0,30),Vector2(0,-40)])
		"puerta":line([Vector2(0,-40),Vector2(0,40)] if c.info.abre else [Vector2(0,40),Vector2(0,-40)])
func pose():
	# Ubicación de la tarjeta sin esperar un cuadro dibujado.
	g.chef.place()
func run():
	create_timer(100).timeout.connect(quit.bind(1))
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.act("Inicio")
	var a=g.vida.afternoon
	var kinds={}
	for recipe in a.RECIPES:
		for step in a.RECIPES[recipe][1]:
			check(g.chef.PASOS.has(step),"sin gesto propio: "+recipe+" / "+step)
	for recipe in a.RECIPES:
		g.vida.state.plate="guardado"
		g.vida.state.meal.clear()
		g.vida.state.mix.clear()
		g.vida.state.bag.append_array(a.missing(recipe))
		a.start(recipe)
		check(a.d.recipe==recipe,"no empieza "+recipe)
		g.house.prepare()
		var guard=0
		var opened=0
		while a.d.recipe==recipe and guard<12000:
			guard+=1
			g._process(.05)
			if g.chef.active() and g.chef.finished<=0:
				var stage=a.d.stage
				check(g.chef.step==a.RECIPES[recipe][1][stage],"otro paso: "+g.chef.step)
				kinds[g.chef.info.g]=true
				pose()
				opened+=1
				# Sin tocar nada el paso no avanza solo.
				for i in 20:g._process(.05)
				check(g.chef.progress==0. and a.d.stage==stage,"avanza solo: "+g.chef.step)
				var rounds=0
				while g.chef.active() and g.chef.finished<=0 and rounds<14:
					gesture(opened)
					rounds+=1
					for i in 12:g._process(.05)
				check(rounds<14,"el gesto no completa: "+recipe+" / "+g.chef.step)
				for i in 80:
					if a.d.stage!=stage or a.d.recipe=="":break
					g._process(.05)
				check(a.d.stage!=stage or a.d.recipe=="","no avanzó: "+recipe+" etapa "+str(stage))
			elif a.d.wait<=0 and not g.chef.active() and g.house.practice<=0 and g.busy=="":
				if g.house.stove.paused(a.d):g.house.stove.toggle(g.house.stove.burner(a.d))
				g.house.prepare()
		check(opened==a.RECIPES[recipe][1].size(),"%s: %d gestos de %d"%[recipe,opened,a.RECIPES[recipe][1].size()])
		check(g.vida.state.plate=="servido","no quedó servido: "+recipe)
		print(recipe," · ",opened," pasos con las manos OK")
		if g.sheet:g.close_panel()
	check(kinds.size()>=11,"faltan gestos: "+str(kinds.keys()))
	# Salir a mitad de paso no pierde la receta ni los ingredientes.
	g.vida.state.plate="guardado"
	g.vida.state.bag.append_array(a.missing("Pizza de Mora"))
	a.start("Pizza de Mora")
	g.house.prepare()
	for i in 400:
		g._process(.05)
		if g.chef.active():break
	pose()
	var e=InputEventScreenTouch.new()
	e.position=g.chef.close_button();e.pressed=true
	root.push_input(e,true)
	check(not g.chef.active() and a.d.recipe=="Pizza de Mora" and a.d.stage==0,"cerrar pierde la receta")
	for i in 60:g._process(.05)
	check(g.face.timer_badge.visible,"falta el botón para seguir cocinando")
	g.face.timer_badge.touch()
	for i in 400:
		g._process(.05)
		if g.chef.active():break
	check(g.chef.active(),"el botón no retoma el paso")
	# Luma ayuda si se la toca.
	pose()
	e=InputEventScreenTouch.new()
	e.position=g.chef.luma_button();e.pressed=true
	root.push_input(e,true)
	for i in 200:
		g._process(.05)
		if a.d.stage==1:break
	check(a.d.stage==1,"Luma no ayuda")
	print("COCINA CON LAS MANOS OK")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.4).timeout
	g.free()
	quit()
