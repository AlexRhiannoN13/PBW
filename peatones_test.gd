extends SceneTree
# Peatones, senda, saludo, lluvia y noche; fuente con deseo.
var g
var fallas=0
func check(ok,msg):
	if not ok:
		fallas+=1
		print("FALLA ",msg)
func medio(p):return g.city.CALZADAS.any(func(q):return q.grow(-.5).has_point(Vector2(p.x,p.z)))
func _initialize():call_deferred("run")
func run():
	create_timer(170).timeout.connect(quit.bind(124))
	g=load("res://principal.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.act("Inicio")
	g.set_process(false)
	var v=g.vivo
	var all=v.peatones.todos
	g.hour=12.
	g.rain=false
	g.mora.position=Vector3(6.1,.055,40.)
	seed(3)
	# Cinco minutos de paseo: cada uno conoce varios lugares y cruza por la senda.
	var known={}
	var donde={}
	var fuera=0
	var dentro=0
	var chats=0
	var greets=0
	var pausas=0
	var quieto={}
	var peor=0.
	var ms=0.
	for a in all:quieto[a.k]=[a.n.position,0.]
	for i in 6000:
		var t0=Time.get_ticks_usec()
		v.peatones.tick(.05)
		ms=maxf(ms,(Time.get_ticks_usec()-t0)/1000.)
		for a in v.paseantes:
			if a.tipo=="bici":v.andar(a,.05,g.mora.position)
		for a in all:
			if a.sitio:known[a.k+str(a.sitio.p)]=true
			if g.city.en_calle(a.n.position):
				if g.city.en_senda(a.n.position):dentro+=1
				elif medio(a.n.position):
					# Pisar el cordón no es cruzar: cuenta quien anda por el medio de la calle.
					fuera+=1
					var cell="%d,%d"%[roundi(a.n.position.x/2.)*2,roundi(a.n.position.z/2.)*2]
					donde[cell]=donde.get(cell,0)+1
			if a.charla>4.96:chats+=1
			if a.hola>1.86:greets+=1
			if a.cruce>1.46:pausas+=1
			if a.n.position.distance_to(quieto[a.k][0])>.5:quieto[a.k]=[a.n.position,0.]
			else:
				quieto[a.k][1]+=.05
				peor=maxf(peor,quieto[a.k][1])
	print(donde)
	print("lugares ",known.size()," senda ",dentro," fuera ",fuera," charlas ",chats," saludos ",greets," pausas ",pausas," quieto ",snappedf(peor,.1)," ms ",snappedf(ms,.1))
	check(known.size()>all.size()*4,"van siempre a los mismos lugares")
	check(dentro>200,"nadie cruza por la senda")
	check(fuera<dentro*.05,"cruzan por cualquier lado %d/%d"%[fuera,dentro])
	check(chats>0,"nadie conversa")
	check(pausas>3,"nadie mira antes de cruzar")
	check(peor<45.,"alguien quedó trabado %.1f"%peor)
	# Quien pasa caminando al lado de Mora se para, la mira y la saluda con la mano.
	for a in all:
		v.peatones.soltar(a)
		v.peatones.ubicar(a,Vector3(6.1,.055,34.))
		a.estado="camina"
		v.peatones.ocupar(a,{"p":Vector3(6.1,0,46.),"mira":Vector3(6.1,0,50),"act":"Pasar","t":2.,"de":null})
		a.pide=a.sitio.p
		a.hola=0.
		a.hola_en=0.
		a.charla=0.
		a.charla_en=99.
		var saluda=false
		for i in 200:
			v.peatones.tick(.05)
			if a.hola>.4 and a.hola<1.2:
				var d=g.mora.position-a.n.position
				saluda=absf(angle_difference(a.n.rotation.y,atan2(d.x,d.z)))<.2 and a.arms[1][0].rotation.z>1.5 or a.con_paraguas and g.rain
				if saluda:break
		check(saluda,a.k+" no saluda a Mora")
	# Lluvia: paraguas abierto o refugio bajo un toldo.
	g.rain=true
	for i in 2400:v.peatones.tick(.05)
	for a in all:
		if a.con_paraguas:check(a.paraguas.visible,a.k+" sin paraguas")
		else:check(a.sitio!=null and a.sitio.act=="Esperar" and a.estado=="hace",a.k+" se moja: "+a.estado)
	g.rain=false
	for i in 200:v.peatones.tick(.05)
	check(all.all(func(a):return a.sitio==null or a.sitio.act!="Esperar" or a.estado!="hace"),"siguen esperando sin lluvia")
	# La noche llega de a poco: vuelven caminando y al rato no queda nadie.
	for i in 3000:
		g.hour=minf(22.5,20.3+i*.001)
		v.peatones.tick(.05)
	var out=all.filter(func(a):return a.estado!="casa").size()
	check(out==0,"quedan en la calle %d"%out)
	g.hour=9.
	for i in 100:v.peatones.tick(.05)
	check(all.any(func(a):return a.estado!="casa"),"nadie sale a la mañana")
	# Se los toca y responden.
	var one=all[0]
	one.hola=0.
	check(g.home.items.has(one.k),"no se puede tocar")
	check(v.use(one.k) and one.hola>2.,"no responde al toque")
	# Fuente: la moneda vuela, cae y la fuente baila; después se calma.
	g.mora.position=Vector3(-7.7,.055,28)
	check(g.vida.interact("Fuente")!=false,"la fuente no responde")
	check(g.fuente.moneda.visible,"no hay moneda")
	for i in 60:g.fuente.tick(.05)
	check(not g.fuente.moneda.visible and g.fuente.brillo>.9,"la fuente no festeja")
	for i in 300:g.fuente.tick(.05)
	check(g.fuente.brillo<.05,"la fiesta no termina")
	await create_timer(2.5).timeout
	print("PEATONES OK" if fallas==0 else "PEATONES MAL %d"%fallas)
	quit(1 if fallas else 0)
