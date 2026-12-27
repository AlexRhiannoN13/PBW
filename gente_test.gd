extends SceneTree
# Vida del barrio: rutinas, reservas, filas, sin superposiciones, amistad, visitas, fiesta y guardado.
var g
var fallas=0
func _initialize():call_deferred("run")
func check(ok_now,label):
	if not ok_now:
		fallas+=1
		print("FALLA ",label)
func press(c,p):
	for down in [true,false]:
		var e=InputEventScreenTouch.new()
		e.pressed=down
		e.position=c.at(p)
		g._input(e)
func steps(n,dt=.05):for i in n:g._process(dt)
func run():
	create_timer(170).timeout.connect(quit.bind(124))
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.act("Inicio")
	g.set_process(false)
	town()
	queue()
	friends()
	visits()
	party()
	saved()
	print("GENTE ","OK" if fallas==0 else "CON FALLAS")
	for player in [g.sound.music,g.sound.fx,g.sound.weather]:player.stop()
	await create_timer(.4).timeout
	quit(mini(fallas,100))

# Ocho minutos de barrio con Mora en la plaza.
func town():
	var c=g.city
	var life=g.gente
	g.rain=false
	g.mora.position=Vector3(-5,.055,34)
	life.rng.seed=7
	var estados={}
	var acts={}
	var cruces=0
	var peor=0
	var pegados={}
	var inside_wall=0
	var most=0.
	for i in 9600:
		if i%40==0:g.hour=12.
		var began=Time.get_ticks_usec()
		life.tick(.05)
		most=maxf(most,(Time.get_ticks_usec()-began)/1000.)
		c.tick(.05,g.vida)
		if i%4:continue
		var used={}
		for a in life.todos.values():
			estados[a.estado]=estados.get(a.estado,0)+1
			if a.estado=="hace":acts[a.sitio.act]=acts.get(a.sitio.act,0)+1
			if a.sitio:
				var id=str(a.sitio.p)
				check(not used.has(id) and a.sitio.de==a,"lugar compartido "+id)
				used[id]=true
			if a.path.size() and not life.libre(a.n.position):inside_wall+=1
		var list=life.todos.values()
		for x in list.size():
			for y in range(x+1,list.size()):
				if list[x].estado=="casa" and list[y].estado=="casa":continue
				if list[x].k=="Nina" and g.vecinos.activa:continue
				var id=list[x].k+list[y].k
				if Vector2(list[x].n.position.x-list[y].n.position.x,list[x].n.position.z-list[y].n.position.z).length()<.34:
					pegados[id]=pegados.get(id,0)+1
					cruces+=1
					if pegados[id]>peor:
						peor=pegados[id]
						if peor>4:print(id," ",list[x].estado," ",list[y].estado," ",list[x].n.position," ",list[x].trabado," ",list[y].trabado)
				else:pegados.erase(id)
	print("estados ",estados," actividades ",acts)
	print("superposiciones ",cruces," la más larga ",peor*.2," s · en paredes ",inside_wall," · tick máximo ",snappedf(most,.1)," ms")
	for k in ["casa","camina","hace","fila"]:check(estados.get(k,0)>20,"nadie está en "+k)
	check(acts.size()>=5,"pocas actividades")
	check(peor<=6,"dos vecinos superpuestos")
	check(inside_wall<40,"camina por las paredes")
	g.hour=22.
	for i in 5000:life.tick(.05)
	for a in life.todos.values():
		if not (a.k=="Nina" and g.vecinos.activa):check(a.estado=="casa","de noche no vuelve "+a.k+" "+a.estado)
	print("BARRIO")

func queue():
	g.hour=12.
	var life=g.gente
	var f=life.filas.helado
	var order=[]
	var three=["Ana","Paz","Max"]
	for k in three:
		var a=life.todos[k]
		a.n.position=Vector3(13.4-three.find(k)*1.6,.055,25)
		a.t=999.
		life.planear(a,"helado")
	for i in 60:life.tick(.05)
	check(f.gente.size()>=2,"no hacen fila "+str(f.gente.size()))
	order.append(f.gente[0].k)
	check(f.punto(f.gente[0]).distance_to(f.punto(f.gente[1]))>.9,"fila encimada")
	for i in 1600:
		life.tick(.05)
		if f.gente.size() and f.gente[0].k not in order:order.append(f.gente[0].k)
		if f.gente.is_empty():break
	check(order.slice(0,3)==three,"orden de la fila "+str(order))
	print("FILA")

func friends():
	var life=g.gente
	var m=g.amigos
	g.hour=12.
	var a=life.todos.Ana
	g.mora.position=a.n.position+Vector3(0,0,1.)
	g.rueda.abrir_objetivo("Ana")
	check(m.active() and life.nivel("Ana")==1 and a.estado=="habla","no se conocen")
	press(m,m.boton(0).get_center())
	check(m.modo=="temas","no charla")
	for r in 4:
		var pick=0
		for i in 3:
			if life.gusta("Ana",m.temas[i]):pick=i
		press(m,m.tema(pick).get_center())
		g.time+=30.
	check(m.modo=="menu" and life.puntos.Ana>3,"charlar no acerca")
	press(m,m.boton(1).get_center())
	for i in 900:
		m.late(.03)
		if m.modo!="pelota":break
		if m.ida>.8 and m.ida<1.:press(m,Vector2(106,60))
	check(m.modo=="menu" and m.pases==6,"pelota")
	g.obras.made=[["Jarrón",1]]
	g.obras.refresh()
	press(m,m.boton(2).get_center())
	press(m,m.objeto(m.cosas.find("Jarrón")).get_center())
	for i in 40:m.late(.05)
	check(g.obras.count("Jarrón")==0 and life.regalos.Ana==["Jarrón"] and "Jarrón" in life.sabidos.Ana,"regalo")
	g.vida.state.bag.append("Alfajor")
	press(m,m.boton(3).get_center())
	press(m,m.objeto(m.cosas.find("Alfajor")).get_center())
	for i in 40:m.late(.05)
	check("Alfajor" not in g.vida.state.bag,"merienda")
	check(life.nivel("Ana")>=2,"todavía no son amigas "+str(life.puntos.Ana))
	press(m,m.boton(5).get_center())
	check(a.estado=="sigue","no acompaña")
	g.mora.position=Vector3(-9,.055,33)
	for i in 1200:
		life.tick(.05)
		if a.n.position.distance_to(g.mora.position)<2.3:break
	check(a.n.position.distance_to(g.mora.position)<2.3,"se pierde al acompañar")
	m.album()
	press(m,m.casilla(9).get_center())
	check(m.modo=="ficha" and m.cosa=="Ana","ficha")
	m.leave()
	print("AMISTAD ",life.puntos)

func visits():
	var life=g.gente
	g.mora.position=Vector3(6,.055,-3)
	life.venir("Ana")
	var a=life.todos.Ana
	var arrived=false
	for i in 9000:
		life.tick(.05)
		if a.estado=="visita" and a.n.position.z<3.:arrived=true
		if a.estado=="casa":break
	check(arrived,"no entra a la casa")
	check(a.estado=="casa","no vuelve de la visita "+a.estado)
	print("VISITA")

func party():
	var life=g.gente
	for k in ["Leo","Paz","Dante"]:life.sumar(k,4)
	var before=life.puntos.Leo
	g.fiesta.empezar()
	var f=g.fiesta
	check(f.active() and f.lista.size()>=4,"fiesta vacía")
	for i in 5:press(f,f.vela(i))
	check(f.fase==1,"velitas")
	for i in 20:
		if f.fase!=1:break
		press(f,Vector2(80+16*sin(f.clock*2.4),42))
	check(f.fase==2,"piñata")
	var near=0
	for i in 400:
		steps(1)
		if not f.active():break
		var now=0
		for k in f.lista:
			if life.todos[k].n.position.distance_to(f.CENTRO)<4.5:now+=1
		near=maxi(near,now)
	check(not f.active() and f.adorno==null and life.fiesta==null,"la fiesta no termina")
	check(life.puntos.Leo>before,"la fiesta no une")
	print("FIESTA cerca ",near,"/",f.lista.size())
	check(near>=3,"no llegan los invitados")

func saved():
	g.save()
	var copy=JSON.parse_string(JSON.stringify(g.gente.save()))
	var points=g.gente.puntos.duplicate()
	g.gente.restore({})
	g.gente.restore(copy)
	check(g.gente.puntos==points and g.gente.regalos.Ana==["Jarrón"],"no guarda la amistad")
	g.gente.restore({"puntos":{"Ana":INF,"Zzz":4,"Leo":"x"},"sabidos":7,"dia":-3})
	check(not g.gente.puntos.has("Zzz") and g.gente.dia==0,"acepta datos rotos")
	print("GUARDADO")
