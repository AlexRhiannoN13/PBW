extends RefCounted
# La ciudad en movimiento: paseantes con perro, rodados, patos, mascotas en la veterinaria,
# vendedores que preparan lo que se pide y los sonidos que llegan de cada lugar.
const P=preload("res://parque.gd")
const V=preload("res://viviendas.gd")
const Figura=preload("res://figura.gd")
const LAGUNA=Vector3(-46,0,28)
const RECORRIDOS={
	"vereda":[Vector3(6.1,.055,21.6),Vector3(6.1,.055,66.)],
	"locales":[Vector3(14.5,.055,20.6),Vector3(14.5,.055,66.)],
	"parque":[Vector3(3.,.055,35.1),Vector3(-34.5,.055,35.1),Vector3(-59.,.055,35.1)],
	"paseo":[Vector3(-59.,.055,20.6),Vector3(3.,.055,20.6)],
	"calle":[Vector3(9.3,.055,21.5),Vector3(9.3,.055,66.),Vector3(11.9,.055,66.),Vector3(11.9,.055,21.5)],
	"barrio":[Vector3(5.2,.055,74.44),Vector3(-13.4,.055,74.44)]}
const GENTE_DE_PASO=[["perro","vereda",0,0.],["perro","parque",1,.3],["perro","barrio",2,.5],["bici","calle",0,.1],["monopatin","paseo",0,.4],["monopatin","vereda",1,.6],["perro","locales",3,.2],["bici","calle",1,.62]]
var g
var paseantes=[]
var patos=[]
var migas=0.
var miga=[]
var animales={}
var ricos={}
var mostradores={}
var reloj=0.
var ruido=0.

func setup(game):g=game
func build():
	var c=g.city
	for r in P.parque(c):g.world.solid(r[0],r[1],r[2],r[3])
	for s in [-1,1]:
		g.world.solid(LAGUNA.x+s*3.65,LAGUNA.z,4.9,8.)
		g.world.solid(LAGUNA.x+s*6.45,LAGUNA.z,1.,4.6)
		g.world.solid(LAGUNA.x+s*1.2,LAGUNA.z,.14,10.2)
	for r in [[-60.5,24.,0],[-60.,31.,4],[-52.5,17.,1],[-39.5,17.4,0],[-34.,24.5,1],[-59.5,41.,1],[-58.5,49.,0],[-50.5,55.,4],[-37.5,55.,1],[-25.5,50.,0],[-24.6,43.5,1],[-33.5,38.6,0],[-59.,54.,1],[-28.,57.,4],[-26.,63.5,0]]:
		var leaf=V.plantar(c.node(c,r[0],0,r[1]),r[2])
		leaf.scale=Vector3.ONE*(1.1+.2*sin(r[0]))
		leaf.rotation.y=r[0]
		c.copas.append([leaf,[r[2],1 if r[2] else 0,2,3]])
		g.world.solid(r[0],r[1],.5,.5)
	var n=c.prop("Patos",-37.6,27.2,.7,.7)
	c.sections.Patos=Vector3(-37.6,.055,26.2)
	c.b(n,0,.45,0,.12,.9,.12,"a8643a")
	c.b(n,0,.95,0,.62,.3,.5,"ffd257")
	for i in 5:c.e(n,(i-2)*.11,1.14,.08*sin(i*2.),.17,.13,.15,"e8b478")
	n=c.prop("Glorieta",-42,48,.9,.9)
	c.sections.Glorieta=Vector3(-42,.055,49.5)
	g.musica.drum(n,0,.3,0,.8,.6,"b996f0")
	c.b(n,0,.78,0,.56,.36,.3,"ff8fb7")
	for s in [-1,1]:c.e(n,s*.15,.78,.16,.2,.2,.05,"fff6de")
	for r in [["Picnic",-54.5,43.],["Picnic 2",-30.,45.]]:
		n=c.prop(r[0],r[1],r[2]-.4,.62,.42)
		c.e(n,0,.42,0,.4,.1,.28,"fff6de")
		c.sections[r[0]]=Vector3(r[1],.055,r[2]+1.4)
	for i in 5:
		var duck=c.node(c,LAGUNA.x+(3.9 if i%2 else -3.9)+.5*i,0,LAGUNA.z)
		P.pato(duck,0 if i<3 else 1)
		duck.scale=Vector3.ONE*(1.15 if i<3 else .7)
		patos.append(duck)
	for i in 5:
		miga.append(c.e(c,0,0,0,.09,.08,.09,"e8b478"))
		miga[i].hide()
	for i in GENTE_DE_PASO.size():
		var r=GENTE_DE_PASO[i]
		var walker=c.node(c,0,0,0)
		var made=Figura.armar(walker,"paseante%d"%i,i*7)
		var a={"n":walker,"arms":made.arms,"look":made.look,"tipo":r[0],"ruta":RECORRIDOS[r[1]],"tramo":0,"sentido":1,"paso":i*2.,"vel":{"perro":1.15,"bici":3.6,"monopatin":2.3}[r[0]]*(1.+.07*(i%3)),"extra":null,"correa":null,"freno":0.}
		var path=a.ruta
		walker.position=path[0].lerp(path[1],r[3])
		a.tramo=1
		match r[0]:
			"perro":
				a.extra=c.node(c,walker.position.x+.7,.055,walker.position.z)
				P.perro(a.extra,r[2])
				a.correa=cuerda()
			"bici":
				a.extra=c.node(c,0,0,0)
				P.bicicleta(a.extra,["a566cf","5fc4b0"][r[2]])
			"monopatin":
				a.extra=c.node(c,0,0,0)
				P.monopatin(a.extra,["ff6fae","6fb4f0"][r[2]])
		paseantes.append(a)
	for r in [["helado","Lola"],["cafe","Bruno"]]:
		var f=g.gente.filas[r[0]]
		var stand=c.node(c,24.75,1.12,f.puntos[0].z+.05)
		var row=c.people.filter(func(q):return q[4]==r[1])[0]
		var parts=[]
		if r[0]=="helado":
			var cone=c.node(stand,0,0,0)
			P.cucurucho(cone)
			for i in 3:
				var ball=c.e(stand,[-.08,.09,0.][i],.44+(.17 if i==2 else 0.),0,.25,.23,.25,"ffffff")
				parts.append(ball)
		else:
			g.musica.drum(stand,0,.13,0,.28,.26,"fff6ea")
			g.musica.drum(stand,0,.24,0,.25,.04,"8c5a3c")
			parts=[stand.get_child(stand.get_child_count()-2),c.e(stand,0,.28,0,.2,.07,.2,"fff6ea"),c.e(stand,.25,.06,0,.3,.13,.18,"e49342")]
		stand.scale=Vector3.ONE*1.25
		stand.hide()
		mostradores[r[0]]={"n":stand,"partes":parts,"fila":f,"row":row,"kind":r[0]}

func cuerda():
	var n=MeshInstance3D.new()
	n.mesh=CylinderMesh.new()
	n.mesh.top_radius=.018
	n.mesh.bottom_radius=.018
	n.mesh.height=1.
	n.mesh.radial_segments=5
	n.mesh.rings=0
	n.material_override=g.home.paint("ff6fae")
	g.city.add_child(n)
	return n
func tender(rope,a,b):
	var d=b-a
	if d.length()<.05:return
	rope.position=(a+b)*.5
	var up=d.normalized()
	var side=up.cross(Vector3.FORWARD if absf(up.z)<.9 else Vector3.RIGHT).normalized()
	rope.basis=Basis(side,up*d.length(),side.cross(up))
# Cualquier mascota que acompaña: sigue al costado, trota y se queda quieta cuando la persona para.
func seguir(pet,owner,rope,arm,dt,moving):
	var ahead=Vector3(sin(owner.rotation.y),0,cos(owner.rotation.y))
	var goal=owner.position+ahead*(.55 if moving else .25)+Vector3(ahead.z,0,-ahead.x)*.72
	var d=goal-pet.position
	d.y=0.
	if d.length()>6.:pet.position=goal
	elif d.length()>.06:
		pet.position+=d*minf(1.,dt*3.2)
		pet.rotation.y=lerp_angle(pet.rotation.y,atan2(d.x,d.z) if d.length()>.25 else owner.rotation.y,minf(1.,dt*6.))
	pet.position.y=.03+(.07*absf(sin(reloj*9.)) if moving else .012*sin(reloj*3.))
	if rope:tender(rope,owner.to_global(Vector3(.34,.62,.12)),pet.to_global(Vector3(0,.5,.12)))
	if arm:arm.rotation=Vector3(-.55,0,.12)

func de_dia():return g.hour>7.5 and g.hour<21.5 and not g.rain
func tick(dt):
	reloj+=dt
	var me=g.mora.position
	for a in paseantes:andar(a,dt,me)
	laguna(dt,me)
	for k in mostradores:preparar(mostradores[k],dt)
	mascotas(dt)
	ruido-=dt
	if ruido<=0.:
		ruido=.35
		escuchar(me)
func andar(a,dt,me):
	var n=a.n
	var there=de_dia()
	n.visible=there and n.position.distance_to(me)<46.
	if a.extra:a.extra.visible=n.visible
	if a.correa:a.correa.visible=n.visible
	if not there:return
	var goal=a.ruta[a.tramo]
	var way=goal-n.position
	way.y=0.
	if way.length()<.15:
		if a.ruta.size()==4:a.tramo=(a.tramo+1)%4
		else:
			if a.tramo+a.sentido<0 or a.tramo+a.sentido>=a.ruta.size():a.sentido=-a.sentido
			a.tramo+=a.sentido
		return
	way=way.normalized()
	# Frenan si alguien se cruza adelante; nadie empuja a nadie.
	var stop=false
	var spots=[me]
	for r in g.city.people:
		if r[0].visible and r[0].position.distance_squared_to(n.position)<9.:spots.append(r[0].position)
	for p in spots:
		var d=p-n.position
		d.y=0.
		if d.length()<(1.3 if a.tipo=="perro" else 1.9) and d.normalized().dot(way)>.55:stop=true
	a.freno=move_toward(a.freno,0. if stop else 1.,dt*2.5)
	# Si queda frente a frente un rato, rodea por el costado.
	a.espera=a.get("espera",0.)+dt if stop else 0.
	var side=Vector3(way.z,0,-way.x)
	var move=way*a.vel*a.freno
	if a.espera>1.5:move=side*.8+way*.25
	else:
		var a0=a.ruta[(a.tramo-a.sentido+a.ruta.size())%a.ruta.size()]
		var off=(n.position-a0).dot(side)
		move-=side*clampf(off,-1.,1.)*.6*a.freno if a.ruta.size()<4 else Vector3.ZERO
	n.position+=move*dt
	n.rotation.y=lerp_angle(n.rotation.y,atan2(way.x,way.z),minf(1.,dt*5.))
	if not n.visible:
		if a.extra and a.tipo=="perro":a.extra.position=n.position+side*.72
		return
	var moving=move.length()>.2
	a.paso+=dt*7.*a.vel/1.15
	Figura.vivir(a.look,reloj+a.vel*9.,false)
	match a.tipo:
		"perro":
			if moving:g.gente.caminar(a.arms,a.paso)
			else:g.gente.quieto(a.arms)
			seguir(a.extra,n,a.correa,a.arms[1][0],dt,moving)
		"bici":
			n.position.y=.4
			a.extra.position=Vector3(n.position.x,.02,n.position.z)
			a.extra.rotation.y=n.rotation.y-PI/2
			for i in 2:
				a.arms[i][0].rotation=Vector3(-1.05,0,(1 if i else -1)*.1)
				a.arms[i][1].rotation.x=-.85+(.4*sin(a.paso+i*PI) if moving else 0.)
		"monopatin":
			n.position.y=.2
			a.extra.position=Vector3(n.position.x,.02,n.position.z)+way*.12
			a.extra.rotation.y=n.rotation.y
			for i in 2:a.arms[i][0].rotation=Vector3(-1.15,0,0)
			a.arms[0][1].rotation.x=0.
			a.arms[1][1].rotation.x=.55*sin(a.paso*.6) if moving else 0.

# ---- Laguna ----
func laguna(dt,me):
	var near=me.distance_to(LAGUNA)<46.
	migas=maxf(0.,migas-dt)
	for i in patos.size():
		var duck=patos[i]
		duck.visible=near
		if not near:continue
		var a=reloj*(.16+.03*i)*(1 if i%2 else -1)+i*1.9
		var goal=LAGUNA+Vector3((3.9 if i%2 else -3.9)+1.9*cos(a),0,2.3*sin(a))
		if migas>0.:goal=LAGUNA+Vector3(5.6-.55*(i%3),0,-1.3+.62*i)
		var d=goal-duck.position
		d.y=0.
		# Los de la otra mitad pasan por debajo del puente.
		duck.position+=d.normalized()*minf(d.length(),dt*(2.4 if migas>0. else .8))
		duck.position.y=.02+.025*sin(reloj*2.+i)
		if d.length()>.1:duck.rotation.y=lerp_angle(duck.rotation.y,atan2(d.x,d.z),minf(1.,dt*4.))
		duck.rotation.x=.5*maxf(0.,sin(reloj*6.+i)) if migas>0. and d.length()<.3 else 0.
	for i in miga.size():
		var u=clampf((8.-migas)*1.2-i*.25,0.,1.)
		miga[i].visible=near and migas>1.5+i*.6 and u>0.
		if miga[i].visible:miga[i].position=(me+Vector3(0,1.,0)).lerp(LAGUNA+Vector3(5.7,.06,-1.+.6*i),u)+Vector3.UP*2.4*u*(1.-u)

# ---- Los vendedores preparan de verdad ----
func preparar(r,dt):
	var n=r.n
	var mine=g.mostrador.active() and g.mostrador.fase=="armar" and g.mostrador.local==("Heladería" if r.kind=="helado" else "Café")
	var f=r.fila
	var serving=not f.gente.is_empty() and not f.gente[0].get("propio",false) and f.en_su_lugar(f.gente[0])
	n.visible=(mine or serving) and n.position.distance_to(g.mora.position)<30.
	if not n.visible:return
	var u=f.reloj/f.demora
	for i in r.partes.size():
		var on=u>(i+1)*.24
		if r.kind=="helado":
			if mine:on=i<g.mostrador.bolas.size()
			var tone=g.mostrador.HELADOS[g.mostrador.bolas[i]] if mine and on else g.mostrador.HELADOS[(i*3+int(reloj/9.))%7]
			if on and not r.partes[i].visible:r.partes[i].material_override=g.home.paint(tone)
			elif mine and on:r.partes[i].material_override=g.home.paint(tone)
		elif mine:on=[g.mostrador.lleno>.1,g.mostrador.lleno>.75,g.mostrador.plato.size()>0][i]
		if on and not r.partes[i].visible:
			var full=r.partes[i].scale
			r.partes[i].scale=full*.3
			r.partes[i].create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(r.partes[i],"scale",full,.28)
		r.partes[i].visible=on
	var arms=r.row[3]
	arms[1][0].rotation=Vector3(-1.25-.35*sin(reloj*6.),.25*sin(reloj*3.),0)
	arms[0][0].rotation=Vector3(-1.05,0,.25)
# Lo que alguien compró lo lleva en la mano hasta terminarlo.
func premio(a,place):
	soltar_rico(a)
	if not place in ["Heladería","Café"]:return
	var hold=g.city.node(a.arms[1][0],0,-.6,.1)
	hold.rotation.x=1.35
	if place=="Heladería":
		P.cucurucho(hold)
		for i in 2:g.city.e(hold,[-.05,.06][i],.42+.12*i,0,.24,.22,.24,g.mostrador.HELADOS[g.gente.rng.randi()%7])
	else:
		g.musica.drum(hold,0,.12,0,.2,.26,"fff6ea")
		g.musica.drum(hold,0,.25,0,.22,.04,"8a5fc0")
	ricos[a.k]=[hold,false]
func soltar_rico(a):
	if ricos.has(a.k):
		ricos[a.k][0].queue_free()
		ricos.erase(a.k)

# ---- Mascotas de los vecinos: van a la veterinaria con su dueño ----
func mascotas(dt):
	for a in g.gente.todos.values():
		if ricos.has(a.k):
			if a.estado=="hace":ricos[a.k][1]=true
			if (a.estado!="hace" and ricos[a.k][1]) or a.estado in ["casa","vuelve"]:soltar_rico(a)
		var on=a.get("con_mascota",false) and a.estado!="casa"
		if on and not animales.has(a.k):
			var pet=g.city.node(g.city,a.n.position.x+.7,.03,a.n.position.z)
			var id=absi(hash(a.k))%5
			if id==4:P.gatito(pet)
			else:P.perro(pet,id)
			animales[a.k]=[pet,cuerda()]
		if not animales.has(a.k):continue
		var r=animales[a.k]
		r[0].visible=on and a.n.visible
		r[1].visible=r[0].visible
		if r[0].visible:seguir(r[0],a.n,r[1],null,dt,a.path.size()>0)
		elif on:r[0].position=a.n.position

# ---- Sonidos por cercanía ----
func escuchar(me):
	if g.house.upper:
		g.sound.ambiente({"murmullo":0.,"pajaros":0.,"ciudad":0.});return
	var outside=g.world.outside_house()
	var people=0.
	for r in g.city.people:
		if r[0].visible:people+=clampf(1.-r[0].position.distance_to(me)/11.,0.,1.)
	for a in paseantes:
		if a.n.visible:
			var d=a.n.position.distance_to(me)
			people+=clampf(1.-d/11.,0.,1.)*.5
			if a.tipo=="bici" and d<6. and a.freno<.6 and randf()<.3:g.sound.suelto("bici",.5)
			if a.tipo=="perro" and d<7. and randf()<.012:g.sound.suelto("ladrido",.35)
	var green=clampf(1.-minf(me.distance_to(Vector3(-13,0,27)),me.distance_to(Vector3(-45,0,38)))/32.,0.,1.)
	g.sound.ambiente({"murmullo":clampf(people*.22,0.,1.) if me.z>13. else 0.,"pajaros":(maxf(green,.25) if outside else 0.)*(1. if g.hour>6. and g.hour<19.5 and not g.rain else 0.),"ciudad":(.5 if me.z>13. else .2) if outside else 0.})
	if people>1.2 and randf()<.05:g.sound.suelto("risa",clampf(people*.16,.15,.55))
	for i in g.gente.pelotas.size():
		var ball=g.gente.pelotas[i]
		if ball.visible and ball.position.distance_to(me)<13. and randf()<.45:g.sound.suelto("rebote",.5*(1.-ball.position.distance_to(me)/13.))
	if me.distance_to(LAGUNA)<12. and randf()<(.35 if migas>0. else .04):g.sound.suelto("pato",.45)

func use(k):
	match k:
		"Patos":
			migas=8.
			g.mora.pose("Saludar",2.4)
			g.world.fun=1.
			g.say("¡Vienen a comer!")
		"Glorieta":
			g.mora.pose("Bailar",6.)
			g.world.fun=1.
			g.sound.note("piano",1.)
			for i in range(1,6):g.get_tree().create_timer(.32*i,false).timeout.connect(func():g.sound.note("piano",pow(2.,[0,4,7,12,7,4][i]/12.)))
			for a in g.gente.todos.values():
				if a.n.position.distance_to(g.mora.position)<7. and a.estado in ["pasea","hace"]:g.gente.globo(a,"Música",3.)
		"Picnic","Picnic 2":
			g.mora.pose("Sentarse",6.)
			g.world.energy=1.
			g.vida.bag()
		_:return false
	return true
