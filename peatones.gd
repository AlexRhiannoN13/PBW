extends RefCounted
# Quienes pasean por la ciudad deciden a dónde ir: vidrieras, bancos, laguna, fuente, parque o una charla.
# Cruzan por la senda mirando a los dos lados, saludan a Mora, se cubren de la lluvia y vuelven a casa de noche.
# Usan el mismo mapa y los mismos lugares que los vecinos: un comercio nuevo suma solo su vidriera y su reparo.
const Figura=preload("res://figura.gd")
const Molde=preload("res://molde.gd")
const CERCA=26.
const LEJOS=46.
# Lugares sueltos: punto, hacia dónde se mira, qué se hace y segundos.
const SUELTOS=[
	[Vector3(-37.4,0,25.),Vector3(-46,0,28),"Mirar",11.],[Vector3(-37.6,0,31.),Vector3(-46,0,28),"Mirar",11.],
	[Vector3(-5,0,30.7),Vector3(-5,0,28),"Mirar",9.],[Vector3(-7.7,0,28.),Vector3(-5,0,28),"Mirar",9.],
	[Vector3(-20.,0,27.6),Vector3(-21.4,0,29.8),"Mirar",9.],[Vector3(-13.,0,27.2),Vector3(-14,0,29.7),"Mirar",9.],
	[Vector3(-42,0,51.),Vector3(-42,0,48),"Mirar",9.],[Vector3(-56.,0,35.1),Vector3(-46,0,30),"Mirar",7.],
	[Vector3(6.1,0,64.),Vector3(10,0,64.),"Pasar",2.],[Vector3(6.1,0,22.),Vector3(10,0,22),"Pasar",2.],
	[Vector3(-26.,0,69.6),Vector3(-26,0,75),"Pasar",3.],[Vector3(-1.,0,74.4),Vector3(-1,0,80),"Pasar",3.],[Vector3(2.4,0,86.6),Vector3(2.4,0,92),"Pasar",3.]]
var g
var todos=[]
var metas=[]
var refugios=[]
var hogares=[]
var hora_vista=-1.
var turno=0.
var corazon
var rng=RandomNumberGenerator.new()
func setup(game,list):
	g=game
	todos=list
	rng.randomize()
	corazon=load("res://arte/iconos/corazon.png")
	for r in SUELTOS:metas.append({"p":r[0],"mira":r[1],"act":r[2],"t":r[3],"de":null})
	for l in g.city.locales:
		if l.tipo=="casa":continue
		for s in [-1.,1.]:
			var x=s*(l.vano+1.3)
			metas.append({"p":l.frente.to_global(Vector3(x,0,1.5)),"mira":l.frente.to_global(Vector3(x,0,-1.)),"act":"Vidriera","t":8.,"de":null})
		for x in [-1.5,-.5,.5,1.5]:refugios.append({"p":l.frente.to_global(Vector3(x,0,.95)),"mira":l.frente.to_global(Vector3(x,0,6.)),"act":"Esperar","t":3.,"de":null})
	for k in g.city.residents:hogares.append(g.city.residents[k].home)
	for i in todos.size():
		var a=todos[i]
		a.merge({"k":"Paseante %d"%i,"path":[],"i":0,"pide":null,"estado":"hace","t":.2*i,"sitio":null,"ultimo":null,"trabado":0.,"falta":999.,"globo_t":0.,"resto":0.,"hogar":hogares[(i*3)%hogares.size()],"hola":0.,"hola_en":2.+i,"charla":0.,"charla_en":8.+i*3.,"con":null,"cruce":0.,"en_calle":false,"con_paraguas":i%2==0,"paraguas":null},true)
		var bubble=Sprite3D.new()
		a.n.add_child(bubble)
		bubble.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		bubble.pixel_size=.009
		bubble.no_depth_test=true
		bubble.hide()
		a.globo=bubble
		if a.con_paraguas:a.paraguas=paraguas(a.n,["8a5fd0","ff7fb0","4aa3d8","ffb03a","5fbf8a","e8605a"][i%6])
func paraguas(parent,c):
	var m=Molde.new()
	m.palo_v(0,1.55,0,.022,1.25,"8a8496")
	for i in 8:
		var a=i*TAU/8.
		m.bola(cos(a)*.3,2.02,sin(a)*.3,.74,.3,.74,c if i%2 else Color(c).lightened(.45).to_html(false))
	m.bolita(0,2.26,0,.08,.14,.08,"fff6de")
	var n=m.poner(parent,Vector3(.3,0,.12))
	n.hide()
	return n
func tarde():return g.hour<7.4 or g.hour>20.6
func soltar(a):
	if a.sitio:
		a.sitio.de=null
		a.sitio=null
func ocupar(a,s):
	soltar(a)
	s.de=a
	a.sitio=s
	a.ultimo=s.p
func cerca_de(p,list,a):
	var best=null
	for s in list:
		if s.de==null and (best==null or s.p.distance_squared_to(p)<best.p.distance_squared_to(p)):best=s
	return best
# Elige el próximo destino según la hora, la lluvia, la distancia y lo que ya hizo.
func decidir(a):
	soltar(a)
	if tarde():
		a.estado="vuelve"
		a.pide=a.hogar
		return
	if g.rain and not a.con_paraguas:
		var s=cerca_de(a.n.position,refugios,a)
		if s:
			ocupar(a,s)
			a.estado="camina"
			a.pide=s.p
			return
	var list=metas.duplicate()
	if a.tipo=="pie" and not g.rain:list+=g.gente.sitios.banco
	var best=null
	var top=-INF
	for s in list:
		if s.de!=null or s.p==a.ultimo:continue
		var far=s.p.distance_to(a.n.position)
		if far<5.:continue
		var score=rng.randf()*30.-far*.45
		if a.tipo=="monopatin" and s.act!="Pasar":score-=6.
		if s.act=="Vidriera" and g.hour>16.:score+=5.
		# La ciudad se siente más viva donde está Mora.
		if s.p.distance_to(g.mora.position)<16.:score+=9.
		if score>top:
			top=score
			best=s
	if best==null:
		a.estado="hace"
		a.t=3.
		return
	ocupar(a,best)
	a.estado="camina"
	a.pide=best.p
func ubicar(a,p):
	var id=g.mora.near(p)
	a.n.position=Vector3(id.x*.2,.055,id.y*.2)
	a.path=[]
	a.pide=null
	if a.extra:a.extra.position=a.n.position+Vector3(.7,0,0)
# Al dormir o viajar en el tiempo cada uno aparece donde le toca, sin caminar por la noche vacía.
func saltar():
	for i in todos.size():
		var a=todos[i]
		soltar(a)
		a.charla=0.
		a.hola=0.
		if tarde():
			ubicar(a,a.hogar)
			a.estado="casa"
			a.t=2.+i*2.
		else:
			var free=metas.filter(func(s):return s.de==null and s.p.distance_to(g.mora.position)>4.)
			var s=free[rng.randi()%free.size()]
			ocupar(a,s)
			ubicar(a,s.p)
			a.estado="hace"
			a.t=.2*i
func globo(a,tex,secs=2.):
	if tex==null:return
	a.globo.texture=tex
	a.globo.pixel_size=.62/tex.get_width()
	a.globo_t=secs
func tick(dt):
	if hora_vista<0. or absf(g.hour-hora_vista)>.5 and absf(g.hour-hora_vista)<23.5:saltar()
	hora_vista=g.hour
	turno-=dt
	if turno<=0.:
		# Un solo camino por vez, y por la senda.
		for a in todos:
			if a.pide!=null:
				g.gente.camino(a,a.pide)
				turno=.08
				break
	for a in todos:
		var far=a.n.position.distance_to(g.mora.position)
		a.n.visible=a.estado!="casa" and far<LEJOS
		if a.extra:a.extra.visible=a.n.visible
		if a.correa:a.correa.visible=a.n.visible
		if far>CERCA:
			a.resto+=dt
			if a.resto<.2:continue
			vivir(a,a.resto,false)
			a.resto=0.
		else:vivir(a,dt,true)
func usar(k):
	for a in todos:
		if a.k!=k:continue
		a.hola=3.
		a.hola_en=30.
		globo(a,corazon,3.)
		g.mora.rotation.y=atan2(a.n.position.x-g.mora.position.x,a.n.position.z-g.mora.position.z)
		g.mora.pose("Saludar",2.4)
		g.world.fun=minf(1.,g.world.fun+.2)
		if a.tipo=="perro":g.sound.play("guau")
		return true
	return false
func girar(n,p,dt):
	var d=p-n.position
	if Vector2(d.x,d.z).length()>.05:n.rotation.y=lerp_angle(n.rotation.y,atan2(d.x,d.z),minf(1.,dt*6.))
func vivir(a,dt,near):
	var n=a.n
	var me=g.mora.position
	a.globo_t-=dt
	a.globo.visible=near and a.globo_t>0.
	a.globo.position.y=2.5+(.5 if a.paraguas and a.paraguas.visible else 0.)+.06*sin(g.time*4.)
	a.hola_en-=dt
	a.charla_en-=dt
	if a.paraguas:a.paraguas.visible=g.rain
	if a.estado=="casa":
		a.t-=dt
		if a.t<=0. and not tarde() and (not g.rain or a.con_paraguas):
			n.position=a.hogar
			decidir(a)
		return
	# De noche o con la lluvia cada uno cambia de planes enseguida.
	if tarde() and a.estado!="vuelve":decidir(a)
	elif g.rain and not a.con_paraguas and a.estado!="vuelve" and (a.sitio==null or a.sitio.act!="Esperar"):decidir(a)
	var walking=false
	var side=0.
	if g.busy==a.k:
		girar(n,me,dt)
	elif a.hola>0.:
		a.hola-=dt
		girar(n,me,dt)
	elif a.charla>0.:
		a.charla-=dt
		girar(n,a.con.n.position,dt)
	elif a.path.size():
		walking=caminar(a,dt,near)
		if a.cruce>0.:side=.95*sin(a.cruce*3.4)
	elif a.pide==null:
		match a.estado:
			"camina":
				a.estado="hace"
				a.t=a.sitio.t*rng.randf_range(.8,1.3)
			"vuelve":
				if tarde():
					a.estado="casa"
					a.t=rng.randf()*12.
				else:decidir(a)
			"hace":
				a.t-=dt
				if a.sitio:
					if a.sitio.act=="Sentarse":n.position=n.position.lerp(Vector3(a.sitio.p.x,.055+a.sitio.y,a.sitio.p.z),minf(1.,dt*7.))
					girar(n,a.sitio.mira,dt)
				if a.t<=0. and not (a.sitio and a.sitio.act=="Esperar" and g.rain):decidir(a)
	# Nadie se superpone con Mora, aunque ella se le cruce.
	var gap=Vector2(n.position.x-me.x,n.position.z-me.z)
	if not g.house.upper and gap.length()<.64 and not (a.sitio and a.estado=="hace" and a.sitio.act=="Sentarse"):
		gap=gap.normalized()*.64 if gap.length()>.01 else Vector2(.64,0)
		var p=Vector3(me.x+gap.x,n.position.y,me.z+gap.y)
		if g.gente.libre(p):n.position=p
	if near and a.hola_en<=0. and a.charla<=0. and not g.house.upper and gap.length()<3.6:
		var ahead=Vector2(sin(n.rotation.y),cos(n.rotation.y))
		if ahead.dot(-gap.normalized())>.1:
			a.hola=1.9
			a.hola_en=rng.randf_range(40.,70.)
			globo(a,corazon)
	if near and walking and a.charla_en<=0. and not g.rain:conversar(a)
	if n.visible:animar(a,dt,walking,side,near)
	elif a.extra and a.tipo=="perro":a.extra.position=n.position+Vector3(.72,0,0)
# Dos que se cruzan se paran a charlar un momento.
func conversar(a):
	for b in todos:
		if b==a or b.path.is_empty() or b.charla_en>0. or b.hola>0. or b.en_calle or a.en_calle or not b.n.visible:continue
		if b.n.position.distance_to(a.n.position)>1.7:continue
		for pair in [[a,b],[b,a]]:
			pair[0].charla=5.
			pair[0].charla_en=rng.randf_range(50.,90.)
			pair[0].con=pair[1]
			globo(pair[0],g.vida.icon(["Charlar","Música","Helado","Luma"][rng.randi()%4]),4.)
		return
func caminar(a,dt,near):
	var n=a.n
	var speed=a.vel*(1.55 if g.rain and not a.con_paraguas else 1.)
	if not near:
		var left=speed*dt
		while left>0. and a.path.size():
			var goal=a.path[mini(a.i,a.path.size()-1)]
			var d=Vector2(goal.x-n.position.x,goal.z-n.position.z).length()
			n.position=n.position.move_toward(Vector3(goal.x,n.position.y,goal.z),left)
			left-=d
			if left>=0.:a.i+=1
			if a.i>=a.path.size():a.path=[]
		a.en_calle=g.city.en_calle(n.position)
		return true
	# En el cordón se frena, se mira a los dos lados y se deja pasar a la bici que ya está encima.
	if a.cruce>0.:
		a.cruce-=dt
		if a.cruce<=0. and a.paciencia>0. and viene(n.position):
			a.cruce=.3
			a.paciencia-=.3
		return false
	var here=g.city.en_calle(n.position)
	if not here and not a.en_calle:
		var next=a.path[mini(a.i+3,a.path.size()-1)]
		if g.city.en_calle(next):
			a.en_calle=true
			a.cruce=1.5
			a.paciencia=2.4
			return false
	elif here:a.en_calle=true
	elif a.en_calle and not g.city.en_calle(a.path[mini(a.i+4,a.path.size()-1)]):a.en_calle=false
	var left=dt
	while left>0. and a.path.size():
		var bit=minf(left,.07)
		left-=bit
		a.i=g.gente.paso(n,a.path,a.i,bit,speed,a)
		if a.i>=a.path.size():a.path=[]
	if a.trabado>5.:
		a.pide=a.path[-1] if a.path.size() else null
		a.trabado=2.3
	return true
func viene(p):
	for b in g.vivo.paseantes:
		if b.tipo=="bici" and b.freno>.3:
			var d=p-b.n.position
			if d.length()<7. and d.dot(Vector3(sin(b.n.rotation.y),0,cos(b.n.rotation.y)))>0.:return true
	return false
func animar(a,dt,walking,side,near):
	var n=a.n
	a.paso+=dt*7.*a.vel/1.15
	Figura.vivir(a.look,g.time+a.vel*9.+a.hogar.x,a.charla>0.,side)
	if side!=0.:a.look.cabeza.rotation.y=side
	var arms=a.arms
	if a.tipo=="monopatin":
		n.position.y=.2 if walking else .055
		var ahead=Vector3(sin(n.rotation.y),0,cos(n.rotation.y))
		a.extra.position=Vector3(n.position.x,.02,n.position.z)+(ahead*.12 if walking else Vector3(ahead.z,0,-ahead.x)*.5)
		a.extra.rotation.y=n.rotation.y
		if walking:
			for i in 2:arms[i][0].rotation=Vector3(-1.15,0,0)
			arms[0][1].rotation.x=0.
			arms[1][1].rotation.x=.55*sin(a.paso*.6)
		else:g.gente.quieto(arms)
	elif walking:g.gente.caminar(arms,a.paso)
	else:g.gente.quieto(arms)
	if a.estado=="hace" and a.path.is_empty() and a.sitio and a.hola<=0.:
		if a.sitio.act=="Sentarse":
			for i in 2:arms[i][1].rotation.x=-1.4
		elif a.sitio.act=="Vidriera":arms[1][0].rotation.x=-1.35*smoothstep(.2,.8,sin(g.time*.9+a.hogar.x))
	if a.charla>0.:arms[0][0].rotation=Vector3(-.6+.4*sin(g.time*4.+a.hogar.x),0,-.2)
	if a.hola>0.:arms[1][0].rotation=Vector3(0,0,2.5+.35*sin(g.time*11.))
	if a.paraguas and g.rain:arms[1][0].rotation=Vector3(-1.5,0,.1)
	if a.tipo=="perro":g.vivo.seguir(a.extra,n,a.correa,arms[1][0] if a.hola<=0. and not (a.paraguas and g.rain) else null,dt,walking)
