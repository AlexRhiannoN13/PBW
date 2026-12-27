extends SceneTree
# Todas las tareas y los juegos se completan y se pueden cerrar en cualquier paso.
const Gestos=preload("res://qa/gestos.gd")
var g
var bad=0
func check(ok,why):
	if not ok:bad+=1;print("FALLA ",why)
func touch(p,pressed,index=0):
	var e=InputEventScreenTouch.new()
	e.index=index
	e.pressed=pressed
	e.position=g.salon.at(p)
	g.salon.handle(e)
func drag(p,index=0):
	var e=InputEventScreenDrag.new()
	e.index=index
	e.position=g.salon.at(p)
	g.salon.handle(e)
func _initialize():call_deferred("run")
func run():
	create_timer(120).timeout.connect(quit.bind(1))
	seed(7)
	root.size=Vector2i(780,1688)
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.act("Inicio")
	var c=g.chef
	for k in c.tareas.TAREAS:
		if k=="Comer pizza":continue
		var ended=[false,false]
		c.play(k,func():ended[0]=true,Callable(),func():ended[1]=true)
		check(c.doing(k),"no abre "+k)
		check(Gestos.finish(g) and ended[0] and not ended[1],"no termina "+k)
		for i in c.tareas.TAREAS[k].pasos.size():
			ended[1]=false
			c.play(k,Callable(),Callable(),func():ended[1]=true)
			c.task.i=i
			c.next_step()
			c.leave()
			check(ended[1] and g.sheet==null,"no se puede cerrar "+k+" "+str(i))
	print("TAREAS ",c.tareas.TAREAS.size())
	# Bañera: se abre el juego, se sale con energía llena y en un lugar libre.
	g.mora.position=Vector3(-12.,.055,-7.4)
	g.world.energy=.2
	g.interact("Bañera")
	check(c.doing("Bañarse"),"la bañera no abre el juego")
	Gestos.finish(g)
	check(g.world.energy>.9 and g.world.shower==0. and g.home.allowed(g.mora.position,null,.1),"baño")
	# Lavado completo con las manos.
	var a=g.vida.afternoon
	g.mora.position=g.city.sections.Lavadora
	check(a.nearby(),"lejos del lavarropas")
	a.door()
	a.load_play("Pijama")
	Gestos.finish(g)
	check(a.d.wash=="Lista","carga "+a.d.wash)
	a.door()
	a.cycle_play()
	check(c.doing("Detergente"),"detergente")
	Gestos.finish(g)
	a.cycle_play()
	Gestos.finish(g)
	check(a.d.wash=="Lavando","lavado "+a.d.wash)
	a.tick(23.)
	a.door()
	a.cycle_play()
	Gestos.finish(g)
	check(a.d.wash=="En brazos","sacar "+a.d.wash)
	# Cerrar un paso a la mitad no pierde la ropa ni avanza.
	a.cycle_play()
	c.leave()
	check(a.d.wash=="En brazos" and a.d.garment=="Pijama","cerrar pierde la ropa")
	g.mora.position=g.city.sections.Tendedero
	for state in ["Secando","Seca","Recogida","Doblada",""]:
		if state=="Seca":a.tick(50.)
		else:
			if state=="":g.mora.position=g.city.sections.get("Ropa",Vector3(-3.65,.055,-5.4))
			check(a.nearby(),"lejos para "+state+" "+a.destination())
			a.cycle_play()
			Gestos.finish(g)
		check(a.d.wash==state,"ropa: esperaba "+state+" y está "+a.d.wash)
	check(a.d.garment=="","la ropa no llegó al placard")
	print("LAVADO OK")
	# Gimnasio: el gesto mueve a Mora, y al terminar queda en un lugar transitable.
	g.house.upper=true
	for k in ["Pesas","Cinta","Pedales","Yoga","Rebote","Bolsa","Baile"]:
		g.mora.position=g.house.goals[k]
		g.interact(k)
		check(g.house.activity==k and c.doing(k),"no entrena "+k)
		for i in 220:g._process(.05)
		check(g.house.activity==k,"se corta sola "+k)
		Gestos.finish(g)
		check(g.house.activity=="" and g.mora.position.distance_to(g.house.goals[k])<.3,"no baja de "+k)
	print("GIMNASIO OK")
	var s=g.salon
	for k in s.JUEGOS:
		check(g.house.goals.has(k),"sin mueble "+k)
		g.mora.position=g.house.goals[k]
		g.interact(k)
		check(s.active() and s.name_now==k,"no abre "+k)
		var top=0
		for i in (12000 if s.kind=="pool" else 3600):
			g._process(.05)
			if s.over>0.:break
			match s.kind:
				"pool":
					if s.still() and s.aim==null:
						var free=s.balls.slice(1).filter(func(b):return not b["in"])
						if free.is_empty():continue
						# Apunta a la bola y al agujero que mejor quedan en línea.
						var goal=Vector2.UP
						var best=-2.
						for b in free:
							for hole in s.HOLES:
								var way=(hole-b.p).normalized()
								var ghost=b.p-way*7.8-s.balls[0].p
								if ghost.normalized().dot(way)>best:best=ghost.normalized().dot(way);goal=ghost
						touch(Vector2(50,70),true)
						touch(Vector2(50,70)-goal.normalized().rotated(randf_range(-.05,.05))*38.,false)
				"topos":
					for m in s.parts:
						if m[1]>.3 and m[2]<3:touch(m[0],true);touch(m[0],false);break
				"pin":
					if s.ball.y>104. and i%4<2:
						touch(Vector2(20,125),true,0)
						touch(Vector2(80,125),true,1)
					else:s.fingers.clear()
				_:
					var x=s.ball.x
					if s.kind=="estrellas":
						var next=s.parts.filter(func(p):return not p[1] and p[0].y<122.)
						x=50.
						for p in next:
							if p[0].y>top:x=p[0].x
						if next.size():x=next[0][0].x
					elif s.kind!="meta":x+=6.*sin(i)
					if s.fingers.is_empty():touch(Vector2(x,120),true)
					drag(Vector2(x,120))
		check(s.over>0.,"no termina "+k+" "+str(s.score))
		check(s.score>0,"sin puntos en "+k)
		print(k," ",s.score," a ",s.rival," ganó=",s.won)
		for i in 20:g._process(.05)
		s.restart()
		check(s.over==0. and s.score==0,"no reinicia "+k)
		s.leave()
		check(g.sheet==null and g.house.activity=="" and s.records.has(k),"no cierra "+k)
	# Los récords se guardan.
	g.save()
	var saved=g.store.read_save()
	check(JSON.stringify(saved).contains("salon"),"no guarda récords")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.5).timeout
	g.free()
	if bad:quit(1);return
	print("SALON OK")
	quit()
