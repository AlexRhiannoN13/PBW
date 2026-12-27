extends RefCounted
# La vida del barrio: cada vecino tiene nombre, gustos, casa, amistades y una rutina propia.
# Un mismo sistema decide, camina, reserva lugares, hace fila y se sienta para todos.
const Fila=preload("res://fila.gd")
const PERSONAS={
	"Nina":{"rasgo":"Golosa","gustos":["Frutilla","Cocinar"],"obra":"Collar","lugares":["mercado","helado"],"amigos":["Alma","Teo"]},
	"Leo":{"rasgo":"Deportista","gustos":["Pelota","Banana"],"obra":"Barrilete","lugares":["juego","plaza"],"amigos":["Dante","Sol"]},
	"Sol":{"rasgo":"Bailarina","gustos":["Música","Yogur"],"obra":"Collar","lugares":["plaza","cafe"],"amigos":["Iris","Leo"]},
	"Alma":{"rasgo":"Lectora","gustos":["Libros","Medialuna"],"obra":"Jarrón","lugares":["cafe","banco"],"amigos":["Nina","Inés"]},
	"Teo":{"rasgo":"Inventor","gustos":["Robot","Chocolate"],"obra":"Robot","lugares":["mercado","juego"],"amigos":["Nina","Max"]},
	"Iris":{"rasgo":"Jardinera","gustos":["Flor","Pera"],"obra":"Jarrón","lugares":["plaza","banco"],"amigos":["Sol","Paz"]},
	"Dante":{"rasgo":"Goleador","gustos":["Pelota","Naranja"],"obra":"Barrilete","lugares":["juego","helado"],"amigos":["Leo","Ciro"]},
	"Uma":{"rasgo":"Amiga de los animales","gustos":["Luma","Galleta"],"obra":"Collar","lugares":["vete","plaza"],"amigos":["Ana","Paz"]},
	"Ciro":{"rasgo":"Cocinero","gustos":["Cocinar","Queso"],"obra":"Jarrón","lugares":["mercado","cafe"],"amigos":["Dante","Ana"]},
	"Ana":{"rasgo":"Artista","gustos":["Pintar","Alfajor"],"obra":"Jarrón","lugares":["banco","helado"],"amigos":["Uma","Ciro"]},
	"Max":{"rasgo":"Astronauta","gustos":["Estrellas","Caramelo"],"obra":"Robot","lugares":["juego","plaza"],"amigos":["Teo","Inés"]},
	"Inés":{"rasgo":"Música","gustos":["Música","Manzana"],"obra":"Robot","lugares":["cafe","plaza"],"amigos":["Max","Alma"]},
	"Paz":{"rasgo":"Tranquila","gustos":["Flor","Pan"],"obra":"Barrilete","lugares":["banco","vete"],"amigos":["Iris","Uma"]}}
const NIVELES=["Desconocidos","Conocidos","Amigos","Mejores amigos"]
const PISO=[0,1,10,25]
const CERCA=26.
const LEJOS=46.
const AFUERA=9
var g
var todos={}
var sitios={}
var filas={}
var puntos={}
var sabidos={}
var regalos={}
var dia=0
var hora_vista=9.
var reloj=0.
var turno=0.
var visita_en=150.
var fiesta=null
var equipo={}
var pelotas=[]
var rng=RandomNumberGenerator.new()

func setup(game):
	g=game
	rng.randomize()
	var c=g.city
	for r in c.people:
		if not r[4] in PERSONAS:continue
		var home=Vector3(22,.055,14)
		if c.residents.has(r[4]):home=c.residents[r[4]].home
		elif r[4]=="Sol":home=c.residents.Iris.home+Vector3(.9,0,-.5)
		elif r[4]=="Leo":home=c.residents.Dante.home+Vector3(.9,0,-.5)
		var a={"k":r[4],"row":r,"n":r[0],"arms":r[3],"path":[],"i":0,"estado":"casa","plan":[],"sitio":null,"t":rng.randf_range(1.,26.),"home":home,"trabado":0.,"resto":0.,"fila":null,"paso":rng.randf()*6.,"globo":null,"globo_t":0.,"bolsa":null,"vel":rng.randf_range(1.05,1.4),"pide":null}
		r[1]=[]
		todos[r[4]]=a
		if r[4] in ["Sol","Leo"]:a.t=rng.randf_range(0.,2.)
		var bubble=Sprite3D.new()
		a.n.add_child(bubble)
		bubble.position=Vector3(0,2.5,0)
		bubble.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		bubble.pixel_size=.009
		bubble.no_depth_test=true
		bubble.hide()
		a.globo=bubble
	places()

func spot(kind,p,face,act,secs,y=0.,where="fuera"):
	if not sitios.has(kind):sitios[kind]=[]
	sitios[kind].append({"p":p,"mira":face,"act":act,"t":secs,"y":y,"de":null,"clase":kind,"zona":where,"par":-1})
	despejar(p)
# Donde alguien se queda parado no conviene pasar: el camino lo rodea si hay por dónde.
func despejar(p):
	var id=Vector2i(roundi(p.x/.2),roundi(p.z/.2))
	var zone=Rect2i(id-Vector2i(3,3),Vector2i(7,7)).intersection(g.mora.graph.region)
	if zone.has_area():g.mora.graph.fill_weight_scale_region(zone,6.)

func places():
	for x in [-27.,-18.,-10.,.5]:
		for s in [-1,1]:spot("banco",Vector3(x+s*.62,0,26.9),Vector3(x+s*.62,0,20),"Sentarse",16.,.02)
	for i in 4:
		var d=Vector3(sin(i*TAU/4.+.8),0,cos(i*TAU/4.+.8))
		spot("plaza",Vector3(-5,0,28)+d*2.7,Vector3(-5,0,28),"Mirar",9.)
	for x in [-25.6,-9.8]:
		for s in [-1,1]:
			spot("plaza",Vector3(x+s*.62,0,24.),Vector3(x-s,0,24.),"Charlar",12.)
			sitios.plaza[-1].par=sitios.plaza.size()-1+(1 if s<0 else -1)
	for z in [25.]:
		for x in [-21.4,-14.6]:
			for s in [-1,1]:
				spot("juego",Vector3(x+s*1.5,0,z),Vector3(x-s,0,z),"Pelota",18.)
				sitios.juego[-1].par=sitios.juego.size()-1+(1 if s<0 else -1)
	for shop in [["helado","Heladería",25.],["cafe","Café",48.],["vete","Veterinaria",35.]]:
		for j in [-1,1]:
			for s in [-1,1]:spot(shop[0],Vector3(20.55+s*1.11,0,shop[2]+2.63*j),Vector3(20.55,0,shop[2]+2.63*j),"Merienda" if shop[0]!="vete" else "Sentarse",15.,.1,"dentro")
			for s in [-1,1]:
				spot("afuera" if shop[0]!="vete" else "vete",Vector3(15.2,0,shop[2]+2.9*j+s*.78),Vector3(15.2,0,shop[2]+2.9*j),"Merienda" if shop[0]!="vete" else "Sentarse",26.,-.13)
				sitios["afuera" if shop[0]!="vete" else "vete"][-1].par=sitios["afuera" if shop[0]!="vete" else "vete"].size()-1+(1 if s<0 else -1)
		var line=[]
		for i in 4:line.append(Vector3(23.5-i*1.02,.055,shop[2]))
		filas[shop[0]]=Fila.new(shop[1],line,Vector3(26,0,shop[2]),3.6)
		filas[shop[0]].al_atender=served
	for k in g.city.SECTORES:
		for s in [-1,1]:spot("mercado",g.city.sections[k]+Vector3(s*.72,0,0),g.city.sections[k]+Vector3(s*.72,0,3),"Elegir",5.,0.,"dentro")
	# El parque grande: glorieta, orillas de la laguna, picnics y canchita.
	for r in [["parque",-43.1,49.6,-41.1,49.6,"Charlar"],["parque",-47.4,22.,-44.8,22.,"Mirar"],["parque",-38.2,30.,-38.2,31.4,"Charlar"],["parque",-46.6,34.,-45.2,34.,"Charlar"],["picnic",-55.3,43.9,-53.7,43.9,"Merienda"],["picnic",-30.8,45.9,-29.2,45.9,"Merienda"],["partido",-53.,61.,-48.,60.,"Pelota"],["partido",-45.,62.,-40.,61.,"Pelota"]]:
		var one=Vector3(r[1],0,r[2])
		var two=Vector3(r[3],0,r[4])
		var low=-.36 if r[0]=="picnic" else 0.
		var face=Vector3(0,0,-1.) if r[0]=="picnic" else Vector3.ZERO
		spot(r[0],one,Vector3(-46.,0,28.) if r[5]=="Mirar" else two+face,r[5],22.,low)
		sitios[r[0]][-1].par=sitios[r[0]].size()
		spot(r[0],two,Vector3(-46.,0,28.) if r[5]=="Mirar" else one+face,r[5],22.,low)
		sitios[r[0]][-1].par=sitios[r[0]].size()-2
	for till in [["caja","Caja",1.,-.98],["caja2","Caja 2",-3.7,-.98],["caja3","Caja 3",-15.8,.98]]:
		var line=[]
		for i in 3:line.append(Vector3(till[2]+i*till[3],.055,38.3))
		filas[till[0]]=Fila.new(till[1],line,Vector3(till[2],0,41),4.2)
		filas[till[0]].al_atender=served
	for r in g.city.people:
		if r[4]=="Tito":equipo={"n":r[0],"arms":r[3],"path":[],"i":0,"trabado":0.,"pide":null,"t":2.,"caja":null,"paso":0.,"k":"Tito"}
	equipo.caja=g.city.node(equipo.n,0,.86,.44)
	g.city.b(equipo.caja,0,0,0,.52,.36,.36,"d9a066")
	for i in 3:g.city.e(equipo.caja,-.15+i*.15,.22,0,.17,.18,.17,["ff6f86","8fd86f","ffd257"][i])
	for p in [[Vector3(12,0,-5.6),Vector3(12,0,-12),"Mirar"],[Vector3(13.6,0,-3.4),Vector3(13,0,0),"Bailar"],[Vector3(24,0,-4.),Vector3(24,0,-12),"Charlar"],[Vector3(-2,0,-1.6),Vector3(0,0,0),"Bailar"],[Vector3(-20.6,0,-3.2),Vector3(-20.6,0,-6),"Mirar"],[Vector3(-8.4,0,-1.7),Vector3(-8.4,0,-6),"Mirar"],[Vector3(8,0,-1.6),Vector3(12,0,-4),"Charlar"]]:spot("visita",p[0],p[1],p[2],14.,0.,"dentro")

# ---------- Amistad ----------
func nivel(k):
	var p=puntos.get(k,0)
	for i in [3,2,1]:
		if p>=PISO[i]:return i
	return 0
func avance(k):
	var i=nivel(k)
	if i==3:return 1.
	return float(puntos.get(k,0)-PISO[i])/(PISO[i+1]-PISO[i])
func sumar(k,n):
	if not PERSONAS.has(k):return false
	var before=nivel(k)
	puntos[k]=mini(60,puntos.get(k,0)+n)
	if k not in g.vecinos.conocidos:g.vecinos.conocidos.append(k)
	var up=nivel(k)>before
	if up:
		g.sound.play("timbre")
		g.say("♥ "+k+" · "+NIVELES[nivel(k)])
	return up
func amigos_desde(level):return PERSONAS.keys().filter(func(k):return nivel(k)>=level)
func aprender(k,gusto):
	if not sabidos.has(k):sabidos[k]=[]
	if gusto not in sabidos[k]:sabidos[k].append(gusto)
func gusta(k,cosa):return cosa in PERSONAS[k].gustos or cosa==PERSONAS[k].obra
# Cada tres días cumple años alguien distinto.
func cumple():return PERSONAS.keys()[int(dia/3)%PERSONAS.size()] if dia%3==1 else ""

# ---------- Movimiento ----------
func libre(p):
	var cell=Vector2i(roundi(p.x*5),roundi(p.z*5))
	var graph=g.mora.graph
	return graph.is_in_boundsv(cell) and not graph.is_point_solid(cell)
func ir(a,p):
	a.pide=p
# Para la gente cruzar por cualquier lado cuesta más que caminar hasta la senda. A Mora no se le cambia el camino.
func peso_calle(cost):
	var graph=g.mora.graph
	for list in [[g.city.CALZADAS,cost],[g.city.SENDAS,1.]]:
		for r in list[0]:
			var zone=Rect2i(Vector2i((r.position*5.).ceil()),Vector2i((r.size*5.).floor())).intersection(graph.region)
			if zone.has_area():graph.fill_weight_scale_region(zone,list[1])
func camino(a,p):
	var m=g.mora
	a.path=[]
	a.i=0
	a.trabado=0.
	a.tramo=-1
	peso_calle(5.)
	var ids=m.graph.get_id_path(m.near(a.n.position),m.near(p))
	peso_calle(1.)
	for id in ids:a.path.append(Vector3(id.x*.2,.055,id.y*.2))
	a.pide=null
	return not a.path.is_empty()

# Un paso hacia el destino, esquivando a los demás y sin meterse en paredes.
func paso(n,path,i,dt,speed,agent=null):
	while i<path.size()-1 and Vector2(path[i].x-n.position.x,path[i].z-n.position.z).length()<.24:i+=1
	var goal=path[i]
	var d=Vector2(goal.x-n.position.x,goal.z-n.position.z)
	if d.length()<.06:return i+1 if i==path.size()-1 else i
	var way=d.normalized()
	var push=Vector2.ZERO
	var far=Vector2(path[-1].x-n.position.x,path[-1].z-n.position.z).length()
	var ease_off=1.
	if agent==null or agent.trabado<2.2:
		for near in cercanos(n):
			var other=near[0]
			var o=Vector2(n.position.x-other.x,n.position.z-other.z)
			var gap=o.length()
			if gap>.95 or gap<.001:continue
			push+=o/gap*(.95-gap)*1.5
			# Si van para el mismo lado, el de atrás le deja lugar al de adelante.
			if gap<.75 and way.dot(-o/gap)>.25 and way.dot(near[1])>.4:ease_off=.3
			# De frente, cada uno se corre a su derecha.
			if way.dot(-o/gap)>.35 and far>.7:push+=Vector2(-way.y,way.x)*(.95-gap)*2.2
	var speed_now=speed*dt*ease_off
	var move=(way+push).limit_length(1.)*speed_now
	if push==Vector2.ZERO:move=way*minf(speed_now,d.length())
	var straight=way*minf(speed_now,d.length())
	var moved=false
	for option in [move,straight,Vector2(move.x,0),Vector2(0,move.y)]:
		if option.length()<speed_now*.25:continue
		var next=n.position+Vector3(option.x,0,option.y)
		if libre(next):
			n.position=next
			moved=true
			break
	if not moved:
		# En una esquina se vuelve al centro del camino, que siempre está libre.
		var back=path[maxi(0,i-1)]
		if Vector2(back.x-n.position.x,back.z-n.position.z).length()<.08:back=goal
		n.position=n.position.move_toward(Vector3(back.x,n.position.y,back.z),speed_now)
	if agent!=null:
		# Cuenta avanzar, no moverse: dar vueltas alrededor de una esquina también es estar trabado.
		var left=Vector2(goal.x-n.position.x,goal.z-n.position.z).length()
		if agent.get("tramo",-1)!=i or left<agent.falta-.01:
			agent.tramo=i
			agent.falta=left
			agent.trabado=maxf(0.,agent.trabado-dt*2.)
		else:agent.trabado+=dt
	n.rotation.y=lerp_angle(n.rotation.y,atan2(way.x,way.y),minf(1.,dt*7.))
	return i
func cercanos(n):
	var out=[]
	for r in g.city.people:
		if r[0]!=n and r[0].visible and absf(r[0].position.x-n.position.x)<1. and absf(r[0].position.z-n.position.z)<1.:out.append([r[0].position,Vector2(sin(r[0].rotation.y),cos(r[0].rotation.y))])
	for a in g.vivo.paseantes:
		if a.n!=n and a.n.visible and absf(a.n.position.x-n.position.x)<1. and absf(a.n.position.z-n.position.z)<1.:out.append([a.n.position,Vector2(sin(a.n.rotation.y),cos(a.n.rotation.y))])
	if not g.house.upper and g.mora.position.distance_to(n.position)<1.:out.append([g.mora.position,Vector2(sin(g.mora.rotation.y),cos(g.mora.rotation.y))])
	return out
func caminar(arms,t):
	for i in 2:
		arms[i][1].rotation.x=sin(t)*.5*(1 if i else -1)
		arms[i][0].rotation=Vector3(-sin(t)*.42*(1 if i else -1),0,0)
func quieto(arms):
	for i in 2:
		arms[i][1].rotation.x=0.
		arms[i][0].rotation=Vector3.ZERO

# ---------- Rutina ----------
func de_noche():return g.hour<7.5 or g.hour>20.5
func conversa(a):
	if a.estado=="habla":return true
	if a.estado!="hace" or a.sitio==null or not a.sitio.act in ["Charlar","Merienda","Sentarse"]:return false
	return sitios.values().any(func(list):return list.any(func(s):return s!=a.sitio and s.de!=null and s.p.distance_to(a.sitio.p)<2.5 and s.de.get("estado","")=="hace"))
func soltar(a):
	if a.sitio:
		if a.sitio.has("en"):a.n.position=Vector3(a.sitio.p.x,.055,a.sitio.p.z)
		a.sitio.de=null
		a.sitio=null
	if a.fila:
		a.fila.salir(a)
		a.fila=null
	a.n.position.y=.055
func reservar(a,kind):
	var free=sitios.get(kind,[]).filter(func(s):return s.de==null)
	if free.is_empty():return null
	# Si alguien conocido ya está en un lugar de a dos, se le suma.
	var pick=free[rng.randi()%free.size()]
	for s in free:
		if s.par>=0 and sitios[kind][s.par].de!=null:
			pick=s
			if sitios[kind][s.par].de.k in PERSONAS[a.k].amigos:break
	pick.de=a
	a.sitio=pick
	return pick
func afuera():return todos.values().filter(func(a):return a.estado!="casa").size()

func elegir(a):
	soltar(a)
	if de_noche() or a.n.has_meta("cansado") or (a.estado=="casa" and afuera()>=AFUERA):volver(a);return
	var options={"banco":1.,"plaza":1.,"juego":1.,"helado":1.,"cafe":1.,"vete":.4,"mercado":1.,"hamacas":1.,"subibaja":.6,"calesita":1.1,"afuera":1.2,"picnic":.9,"parque":1.1,"partido":.9}
	if not g.plaza.funcion().is_empty():options.funcion=6.
	if g.rain:for k in ["banco","plaza","juego","hamacas","subibaja","calesita","funcion","afuera","picnic","parque","partido"]:options.erase(k)
	for k in PERSONAS[a.k].lugares:
		if options.has(k):options[k]+=2.
	if g.hour<11 and options.has("cafe"):options.cafe+=1.5
	if g.hour>14 and options.has("helado"):options.helado+=1.
	var sum=0.
	for v in options.values():sum+=v
	var roll=rng.randf()*sum
	var kind=""
	for k in options:
		roll-=options[k]
		kind=k
		if roll<=0.:break
	planear(a,kind)
func planear(a,kind):
	a.con_mascota=kind=="vete" or (kind in ["parque","plaza"] and absi(hash(a.k))%3==0)
	match kind:
		"helado","cafe":a.plan=[["fila",kind],["sitio","afuera" if rng.randf()<.6 and not g.rain else kind]]
		"mercado":a.plan=[["sitio","mercado"],["sitio","mercado"],["fila","caja"],["casa"]]
		_:a.plan=[["sitio",kind]]
	seguir(a)
func seguir(a):
	soltar(a)
	if a.plan.is_empty() or de_noche():elegir(a);return
	var step=a.plan.pop_front()
	match step[0]:
		"sitio":
			var s=reservar(a,step[1])
			if s==null:
				a.estado="pasea"
				a.t=2.+rng.randf()*3.
				return
			a.estado="camina"
			ir(a,s.p)
		"fila":
			var f=filas[step[1]]
			if step[1]=="caja":
				# Cada uno elige la caja con menos gente.
				for k in ["caja2","caja3"]:
					if filas[k].gente.size()<f.gente.size() or (filas[k].gente.size()==f.gente.size() and rng.randf()<.4):f=filas[k]
			# El lugar se toma al llegar, no desde lejos: así el orden es el que se ve.
			a.estado="acerca"
			a.meta=f
			a.t=0.
			ir(a,f.cola())
		"casa":volver(a)
func volver(a):
	soltar(a)
	a.plan=[]
	if a.estado=="casa":
		a.t=8.+rng.randf()*30.
		return
	a.estado="vuelve"
	ir(a,a.home)
func served(a):
	a.fila=null
	if not a.has("k"):return
	if a.plan.size()>0 and a.plan[0][0]=="casa":bolsa(a,true)
	for f in filas.values():
		if f.al_atender.is_valid() and f.mira.distance_to(a.n.position)<6.:g.vivo.premio(a,f.nombre)
	globo(a,"Saludar",1.4)
	seguir(a)
func bolsa(a,on):
	if on and a.bolsa==null:
		a.bolsa=g.city.node(a.arms[1][0],0,-.62,.06)
		g.city.b(a.bolsa,0,0,0,.3,.36,.24,"f0c591")
		for i in 2:g.city.e(a.bolsa,-.06+i*.12,.2,0,.14,.16,.14,["ff6f86","8fd86f"][i])
	elif not on and a.bolsa:
		a.bolsa.free()
		a.bolsa=null
func globo(a,k,secs=2.2):
	var tex=g.signs.get_icon(k)
	if tex==null:tex=g.vida.icon(k)
	if tex==null:return
	a.globo.texture=tex
	a.globo_t=secs

# ---------- Mora con la gente ----------
func hablar(k):
	var a=todos[k]
	a.antes=a.estado
	a.estado="habla"
func despedir(k):
	var a=todos[k]
	if a.estado!="habla":return
	a.estado=a.get("antes","pasea")
	if a.estado in ["camina","fila","vuelve","acerca"]:
		ir(a,a.sitio.p if a.sitio and a.estado=="camina" else (a.fila.punto(a) if a.fila else (a.meta.cola() if a.estado=="acerca" else a.home)))
	elif a.estado in ["puerta","pasea"]:a.t=2.
func invitar(k):
	var a=todos[k]
	soltar(a)
	a.plan=[]
	a.estado="visita"
	a.antes="visita"
	a.vistos=0
	a.t=0.
	a.llego=a.n.position.z<3.
func acompañar(k):
	var a=todos[k]
	if a.estado=="sigue" or a.get("antes","")=="sigue":
		a.estado="pasea";a.antes="pasea";a.t=.5
		return false
	soltar(a)
	a.plan=[]
	a.estado="sigue"
	a.antes="sigue"
	a.t=240.
	return true
func ring(k):
	var a=todos[k]
	g.sound.play("timbre")
	var home_now=a.estado=="casa"
	soltar(a)
	a.plan=[]
	a.estado="puerta"
	a.t=16.
	ir(a,g.city.residents[k].door)
	return home_now
func donde(k):
	var a=todos[k]
	if a.estado in ["casa","puerta"]:return "Casa"
	if a.estado=="visita" and a.llego:return "Living"
	var p=a.n.position
	if p.z<14:return "Jardín"
	if p.x>13.4 and p.z>20.:return "Heladería" if p.z<30 else ("Veterinaria" if p.z<42 else "Café")
	if p.z<36:return "Plaza"
	return "Súper" if p.z<68 else "Calle"

func tick(dt):
	reloj+=dt
	if g.hour<hora_vista-12.:
		dia+=1
		if cumple()!="":g.say("¡Hoy cumple "+cumple()+"!")
	hora_vista=g.hour
	for f in filas.values():f.tick(dt)
	turno-=dt
	if turno<=0.:
		# Un solo camino por vez, para que nunca se note en la pantalla.
		for a in todos.values():
			if a.pide!=null and not (a.k=="Nina" and g.vecinos.activa):
				camino(a,a.pide)
				turno=.05
				break
	for a in todos.values():
		if a.k=="Nina" and g.vecinos.activa:continue
		var far=a.n.position.distance_to(g.mora.position)
		a.n.visible=far<LEJOS
		if far>CERCA:
			# Lejos se simula más espaciado y sin animar.
			a.resto+=dt
			if a.resto<.2:continue
			vivir(a,a.resto,false)
			a.resto=0.
		else:vivir(a,dt,true)
	visitas(dt)
	pasar_pelotas()
	reponer(dt)

func vivir(a,dt,near):
	a.globo_t-=dt
	a.globo.visible=a.globo_t>0. and near
	if a.globo.visible:a.globo.position.y=2.45+.06*sin(reloj*4.)
	var walking=false
	if a.path.size() and a.estado!="habla":
		var left=dt
		while left>0. and a.path.size():
			var bit=minf(left,.07)
			left-=bit
			a.i=paso(a.n,a.path,a.i,bit,a.vel*(1.7 if a.estado in ["sigue","visita","fiesta"] else 1.),a)
			if a.i>=a.path.size():a.path=[]
		if a.trabado>5.:
			ir(a,a.path[-1] if a.path.size() else a.home)
			a.trabado=2.3
		walking=true
		a.paso+=dt*7.5
		if near:caminar(a.arms,a.paso)
		if a.n.position.z<15.5 and a.n.position.z>11.6:g.house.entrance.request_passage(a.n.position,.28)
	elif near:quieto(a.arms)
	var arrived=not walking and a.pide==null
	match a.estado:
		"casa":
			a.t-=dt
			bolsa(a,false)
			if a.t<=0.:
				a.n.remove_meta("cansado")
				a.t=8.+rng.randf()*20.
				elegir(a)
		"vuelve":
			if arrived:
				a.estado="casa"
				a.t=14.+rng.randf()*40.
		"pasea":
			a.t-=dt
			if a.t<=0.:elegir(a)
		"camina":
			if arrived:
				a.estado="hace"
				a.t=a.sitio.t*rng.randf_range(.8,1.3)
				a.dur=0.
				globo(a,PERSONAS[a.k].gustos[rng.randi()%2])
		"hace":hacer(a,dt,near)
		"acerca":
			var end=a.meta.cola()
			if Vector2(a.n.position.x-end.x,a.n.position.z-end.z).length()<1.7:
				if a.meta.entrar(a):
					a.fila=a.meta
					a.estado="fila"
					ir(a,a.fila.punto(a))
				else:
					# Fila llena: se da una vuelta y prueba después.
					a.path=[]
					a.t+=dt
					if a.t>6.:
						a.estado="pasea"
						a.t=1.
			elif arrived:ir(a,end)
		"fila":
			if arrived:
				if not a.fila.en_su_lugar(a):ir(a,a.fila.punto(a))
				else:girar(a,a.fila.mira,dt)
		"habla":
			# De perfil a Mora y con la cara hacia la cámara.
			girar(a,g.mora.position+Vector3(sin(g.yaw),0,cos(g.yaw))*1.1,dt)
			if near:a.arms[1][0].rotation=Vector3(-.4+.2*sin(reloj*5.),0,.3)
		"puerta":
			if arrived:
				girar(a,a.n.position+Vector3(0,0,-3),dt)
				a.t-=dt
				if a.t<=0.:volver(a)
		"sigue":
			a.t-=dt
			if a.t<=0. or de_noche():volver(a);return
			var gap=a.n.position.distance_to(g.mora.position)
			if gap>2.1 and not g.house.upper and a.pide==null:
				a.resigue=a.get("resigue",0.)-dt
				if a.resigue<=0. or a.path.is_empty():
					a.resigue=.9
					var back=Vector3(sin(g.mora.rotation.y),0,cos(g.mora.rotation.y))
					ir(a,g.mora.position-back*1.3)
			elif gap<1.5:a.path=[]
			if a.path.is_empty():girar(a,g.mora.position,dt)
		"visita":
			if fiesta!=null:
				festejar(a,arrived,dt,near)
				return
			if a.sitio==null:
				if a.vistos>=5 or de_noche():
					g.say(a.k+" · ¡Gracias, Mora!")
					sumar(a.k,1)
					volver(a)
					return
				if reservar(a,"visita")==null:return
				a.dur=0.
				a.t=a.sitio.t
				ir(a,a.sitio.p)
			elif arrived:
				a.llego=true
				hacer(a,dt,near)
		"fiesta":
			if fiesta==null:volver(a)
			else:festejar(a,arrived,dt,near)

func girar(a,p,dt):
	var d=p-a.n.position
	if Vector2(d.x,d.z).length()>.05:a.n.rotation.y=lerp_angle(a.n.rotation.y,atan2(d.x,d.z),minf(1.,dt*8.))
func hacer(a,dt,near):
	var s=a.sitio
	a.dur+=dt
	var goal=Vector3(s.p.x,.055+s.y,s.p.z)
	if s.has("en"):
		# Sentado en algo que se mueve: el lugar viaja con el juego.
		goal=s.en.to_global(Vector3(s.get("lado",0.),s.alto if s.alto<-2. else 0.,0))+Vector3(0,-.12 if s.alto<-2. else s.alto,0)
		if a.dur>1.:a.n.position=goal
	a.n.position=a.n.position.lerp(goal,minf(1.,dt*7.))
	if s.has("en") and s.act=="Sentarse" and s.en in g.plaza.caballos:a.n.rotation.y=s.en.global_rotation.y+PI*.5
	else:girar(a,s.mira,dt)
	if near:gesto(a,s)
	var mate=sitios[s.clase][s.par].de if s.act in ["Charlar","Merienda"] and s.par>=0 and s.zona=="fuera" else null
	if near and s.act in ["Charlar","Merienda"] and a.globo_t<-2.5 and (mate!=null or s.zona=="dentro"):
		globo(a,["Charlar","Música","Pelota","Luma","Helado"][rng.randi()%5] if rng.randf()<.6 else PERSONAS[a.k].gustos[rng.randi()%2],1.8)
	if a.dur<a.t:return
	if a.estado=="visita":
		a.vistos+=1
		soltar(a)
		return
	seguir(a)
func gesto(a,s):
	var arms=a.arms
	match s.act:
		"Sentarse","Merienda":
			for i in 2:arms[i][1].rotation.x=-1.4
			if s.act=="Merienda":arms[1][0].rotation=Vector3(-1.5-.7*maxf(0.,sin(reloj*2.+a.paso)),0,-.25)
			else:arms[0][0].rotation.x=-.5
		"Elegir":arms[1][0].rotation.x=-1.5+.3*sin(reloj*3.)
		"Bailar":
			for i in 2:arms[i][0].rotation=Vector3(0,0,(1 if i else -1)*(1.6+.6*sin(reloj*7.+i)))
			a.n.position.y=.055+.08*absf(sin(reloj*7.))
			a.n.rotation.y+=.25*sin(reloj*3.5)
		"Charlar":arms[0][0].rotation=Vector3(-.6+.4*sin(reloj*4.+a.paso),0,-.2)
		"Pelota":
			for i in 2:arms[i][0].rotation.x=-1.1+.3*sin(reloj*3.)

# Dos personas en los lugares de juego se pasan una pelota de verdad.
func pasar_pelotas():
	var list=sitios.juego+sitios.get("partido",[])
	while pelotas.size()<list.size()/2:
		var ball=g.city.node(g.city,0,0,0)
		g.city.e(ball,0,0,0,.36,.36,.36,"ff7a94")
		g.city.e(ball,0,0,0,.38,.14,.38,"fff1cd")
		pelotas.append(ball)
	for i in pelotas.size():
		var one=list[i*2].de
		var two=list[i*2+1].de
		var ready_one=one!=null and one.estado=="hace"
		var ready_two=two!=null and two.estado=="hace"
		pelotas[i].visible=(ready_one or ready_two) and list[i*2].p.distance_to(g.mora.position)<LEJOS
		if not pelotas[i].visible:continue
		var u=fmod(reloj*.7+i*.4,2.)
		var v=u if u<1. else 2.-u
		if ready_one and ready_two:pelotas[i].position=list[i*2].p.lerp(list[i*2+1].p,lerpf(.16,.84,v))+Vector3.UP*(.8+3.4*fmod(u,1.)*(1.-fmod(u,1.)))
		else:
			var s=list[i*2] if ready_one else list[i*2+1]
			pelotas[i].position=s.p+(s.mira-s.p).normalized()*.55+Vector3.UP*(.25+.75*absf(sin(reloj*4.)))
		pelotas[i].rotation=Vector3(reloj*4.,0,reloj*3.)

# Tito repone: agarra una caja, camina hasta una góndola y acomoda.
func reponer(dt):
	var a=equipo
	var near=a.n.position.distance_to(g.mora.position)
	a.n.visible=near<LEJOS
	if near>CERCA:return
	if a.path.size():
		a.i=paso(a.n,a.path,a.i,dt,1.1,a)
		if a.i>=a.path.size():a.path=[];a.t=5.
		if a.trabado>5.:a.path=[];a.t=0.
		a.paso+=dt*7.
		caminar(a.arms,a.paso)
		for i in 2:a.arms[i][0].rotation=Vector3(-1.25,0,0)
		return
	a.t-=dt
	a.caja.visible=a.t>2.5
	quieto(a.arms)
	girar(a,a.n.position+Vector3(0,0,3),dt)
	a.arms[1][0].rotation.x=-1.5-.6*sin(reloj*4.)
	if a.t<=0.:
		a.caja.show()
		var free=sitios.mercado.filter(func(s):return s.de==null)
		if free.is_empty():a.t=2.
		else:camino(a,free[rng.randi()%free.size()].p)

# Los amigos pasan a saludar cuando Mora está en casa y no está ocupada.
func visitas(dt):
	if fiesta!=null or de_noche() or g.rain or g.house.upper or g.mora.position.z>3.2 or g.sheet or not g.hud.visible or g.house.activity!="":return
	visita_en-=dt
	if visita_en>0.:return
	visita_en=260.+rng.randf()*240.
	if todos.values().any(func(a):return a.estado=="visita"):return
	var list=amigos_desde(2).filter(func(k):return todos[k].estado in ["casa","hace","pasea"] and not (k=="Nina" and g.vecinos.activa))
	if list.is_empty():return
	venir(list[rng.randi()%list.size()])
func venir(k):
	var a=todos[k]
	invitar(k)
	a.path=[]
	a.pide=null
	if a.n.position.distance_to(g.mora.position)>CERCA:a.n.position=Vector3(9.6,.055,17.5)
	globo(a,"Saludar",4.)
	g.sound.play("timbre")
	g.say("¡"+k+" vino a visitarte!")

func festejar(a,arrived,dt,near):
	var i=fiesta.lista.find(a.k)
	if i<0:
		if a.estado=="fiesta":volver(a)
		return
	var p=fiesta.lugar(i)
	if a.sitio:soltar(a)
	if a.n.position.distance_to(p)>1.6:
		if arrived:ir(a,p)
	elif arrived:
		a.llego=true
		girar(a,fiesta.centro,dt)
		if near:
			for j in 2:a.arms[j][0].rotation=Vector3(0,0,(1 if j else -1)*(1.7+.7*sin(reloj*7.+j+i)))
			a.n.position.y=.055+.1*absf(sin(reloj*6.+i))

func save():return {"puntos":puntos,"sabidos":sabidos,"regalos":regalos,"dia":dia}
func restore(d):
	puntos.clear()
	sabidos.clear()
	regalos.clear()
	dia=0
	if d is Dictionary:
		var saved=d.get("puntos",{})
		if saved is Dictionary:
			for k in saved:
				if PERSONAS.has(k) and (saved[k] is float or saved[k] is int) and is_finite(saved[k]):puntos[k]=clampi(int(saved[k]),0,60)
		for pair in [[sabidos,d.get("sabidos")],[regalos,d.get("regalos")]]:
			if not pair[1] is Dictionary:continue
			for k in pair[1]:
				if PERSONAS.has(k) and pair[1][k] is Array:pair[0][k]=pair[1][k].filter(func(s):return s is String and s.length()<24).slice(-12)
		if (d.get("dia") is float or d.get("dia") is int) and is_finite(d.dia):dia=maxi(0,int(d.dia))
	g.casas.refresh()
	# Quien ya era conocido en una partida anterior lo sigue siendo.
	for k in g.vecinos.conocidos:
		if PERSONAS.has(k):puntos[k]=maxi(1,puntos.get(k,0))
# Las referencias cruzadas entre vecinos y lugares se sueltan a mano al cerrar.
func apagar():
	for a in todos.values():a.clear()
	equipo.clear()
	todos.clear()
	sitios.clear()
	filas.clear()
