extends "res://tarjeta.gd"
# Todo lo que Mora hace con los vecinos: álbum, charla con dibujos, pelota, regalos e invitaciones.
const TEMAS=["Música","Pelota","Libros","Luma","Cocinar","Pintar","Estrellas","Flor","Robot","Frutillas"]
const ACCIONES=["Charlar","Jugar","Regalar","Merienda","Invitar","Caminar"]
const COLOR=["ffd0ea","b6f0c2","ffe08a","ffdf9b","d9ccff","c9ecff"]
var modo="album"
var quien=""
var temas=[]
var rondas=0
var animo=0.
var pena=0.
var cosas=[]
var vuelo=-1.
var cosa=""
var pases=0
var ida=0.
var golpe=0.
var pagina=0
var ultimo={}
func setup(game):g=game
func album():
	quien=""
	modo="album"
	open_card("Mis amigos")
# Encontrarse con alguien del barrio.
func meet(k):
	quien=k
	modo="menu"
	animo=1.
	var gente=g.gente
	var a=gente.todos[k]
	if a.estado!="habla":gente.hablar(k)
	open_card(k)
	if gente.nivel(k)==0:sumar(1,"hola")
	g.mora.pose("",0)
	g.mora.path.clear()
	var d=a.n.position-g.mora.position
	if d.length()<6.:
		g.mora.rotation.y=atan2(d.x,d.z)
		g.free_cam=false
		g.radius=9.
		g.pitch=.36
		# De costado y del lado con menos cosas en el medio: se ven las dos caras.
		g.yaw=wrapf(g.mora.rotation.y+PI*.5,-PI,PI)
		var middle=g.mora.position+d*.5
		var best=99
		for side in [.5,-.5]:
			var way=Vector3(sin(g.mora.rotation.y+PI*side),0,cos(g.mora.rotation.y+PI*side))
			var walls=0
			for i in 8:
				if not gente.libre(middle+way*(i+1)*.8):walls+=1
			if walls<best:
				best=walls
				g.yaw=wrapf(g.mora.rotation.y+PI*side,-PI,PI)
	g.sound.play("clic")
func sumar(n,why):
	# La misma acción repetida al toque alegra igual, pero no suma de nuevo.
	var key=quien+why
	if g.time-ultimo.get(key,-99.)<25. and why!="hola":return
	ultimo[key]=g.time
	g.gente.sumar(quien,n)
func closed():
	if quien!="":g.gente.despedir(quien)
	quien=""
	g.autofocus()

func foco():
	if quien=="":return null
	var p=g.gente.todos[quien].n.position
	return (p+g.mora.position)*.5 if p.distance_to(g.mora.position)<5. else null

func boton(i):return Rect2(58+(i%3)*34.4,6+floori(i/3.)*47,32.4,44)
func casilla(i):return Rect2(1+(i%5)*32,1+floori(i/5.)*33,30.5,31.5)
func tema(i):return Rect2(58+i*34.4,40,32.4,40)
func objeto(i):return Rect2(58+(i%4)*25.7,14+floori(i/4.)*27,24,25)

func toca(p,_id):
	match modo:
		"album":
			var names=g.gente.PERSONAS.keys()
			for i in names.size():
				if casilla(i).has_point(p):
					quien=""
					modo="ficha"
					cosa=names[i]
					g.sound.play("clic")
					return
			if Rect2(97,67,62,32).has_point(p):
				g.fiesta.empezar()
		"ficha":
			if Rect2(2,84,40,15).has_point(p):modo="album";return
			if Rect2(60,74,46,24).has_point(p):
				var k=cosa
				leave()
				visitar(k)
			elif Rect2(111,74,46,24).has_point(p) and g.gente.nivel(cosa)>0:
				var k=cosa
				leave()
				g.gente.invitar(k)
				g.say(k+" · ¡Voy para tu casa!")
		"menu":
			for i in 6:
				if boton(i).has_point(p):elegir(ACCIONES[i]);return
		"temas":
			for i in 3:
				if tema(i).has_point(p):hablar(temas[i],tema(i).get_center());return
			atras(p)
		"cosas":
			for i in cosas.size():
				if objeto(i).has_point(p) and vuelo<0.:
					cosa=cosas[i]
					vuelo=0.
					g.sound.play("clic")
					return
			atras(p)
		"pelota":
			if Rect2(2,84,40,15).has_point(p):atras(p);return
			patear()
func atras(p):
	if Rect2(2,84,40,15).has_point(p):modo="menu"

func elegir(k):
	g.sound.play("clic")
	match k:
		"Charlar":
			modo="temas"
			rondas=0
			sortear()
		"Jugar":
			modo="pelota"
			pases=0
			ida=0.
		"Regalar","Merienda":
			cosas=[]
			var list=g.obras.OBRAS.keys().filter(func(o):return g.obras.count(o)>0) if k=="Regalar" else g.vida.state.bag+g.vida.state.stock
			for s in list:
				if s not in cosas and (k=="Regalar" or s in g.rueda.Acciones.COMIDAS or s in g.rueda.Acciones.BEBIDAS) and cosas.size()<12:cosas.append(s)
			if k=="Regalar" and "Flor" not in cosas:cosas.append("Flor")
			vuelo=-1.
			modo="cosas"
		"Invitar":
			var name_now=quien
			sumar(1,"invitar")
			g.gente.invitar(name_now)
			leave()
			g.say(name_now+" · ¡Voy para tu casa!")
		"Caminar":
			var name_now=quien
			var on=g.gente.acompañar(name_now)
			if on:sumar(1,"caminar")
			leave()
			g.say(name_now+(" · ¡Te acompaño!" if on else " · ¡Hasta luego!"))
func sortear():
	var loved=TEMAS.filter(func(t):return g.gente.gusta(quien,t))
	var rest=TEMAS.filter(func(t):return t not in loved and t not in temas)
	rest.shuffle()
	temas=rest.slice(0,3)
	if not loved.is_empty() and randf()<.75:temas[randi()%3]=loved[randi()%loved.size()]
func hablar(k,p):
	rondas+=1
	animo=1.
	g.gente.globo(g.gente.todos[quien],k,2.)
	if g.gente.gusta(quien,k):
		g.gente.aprender(quien,k)
		sumar(3,"tema")
		burst(p,16,["ff5f86","ffb0c8","ffd257"])
		g.sound.play("timbre")
		pena=0.
	else:
		sumar(1,"charla")
		burst(p,6)
		g.sound.play("clic")
	if rondas>=4:modo="menu"
	else:sortear()
func entregar():
	animo=1.4
	var loved=g.gente.gusta(quien,cosa)
	var obra=cosa in g.obras.OBRAS
	if obra:
		g.obras.take(cosa)
		if not g.gente.regalos.has(quien):g.gente.regalos[quien]=[]
		g.gente.regalos[quien].append(cosa)
		g.gente.regalos[quien]=g.gente.regalos[quien].slice(-12)
		g.casas.refresh()
	elif cosa!="Flor":
		if cosa in g.vida.state.bag:g.vida.state.bag.erase(cosa)
		else:g.vida.state.stock.erase(cosa)
		g.world.food=minf(1.,g.world.food+.25)
		g.mora.pose("Comer",1.4)
		g.sound.play("comer")
	if loved:g.gente.aprender(quien,cosa)
	var extra=3 if g.gente.cumple()==quien else 0
	sumar((6 if loved else 3)+extra if obra else (4 if loved else 2)+extra,"regalo"+cosa)
	burst(Vector2(27,40),22 if loved else 12,["ff5f86","ffb0c8","ffd257"])
	g.sound.play("timbre")
	g.save()
	modo="menu"
func patear():
	# La pelota llega cuando el aro se cierra: hay tiempo de sobra.
	if ida>.62 and ida<1.12:
		pases+=1
		ida=-1.
		golpe=1.
		g.sound.play("madera")
		burst(Vector2(106,74),8)
		g.mora.pose("Saltar",.35)
		if pases>=6:
			sumar(4,"pelota")
			g.world.fun=1.
			burst(Vector2(106,40),24)
			g.sound.play("timbre")
			animo=1.4
			modo="menu"
func late(dt):
	animo=maxf(0.,animo-dt*.7)
	golpe=maxf(0.,golpe-dt*3.)
	if quien!="":
		var a=g.gente.todos[quien]
		var d=a.n.position+Vector3(sin(g.yaw),0,cos(g.yaw))*1.1-g.mora.position
		if d.length()<6.:g.mora.rotation.y=lerp_angle(g.mora.rotation.y,atan2(d.x,d.z),minf(1.,dt*6.))
		if modo=="menu" and a.estado!="habla":g.gente.hablar(quien)
	if modo=="cosas" and vuelo>=0.:
		vuelo+=dt*1.6
		if vuelo>=1.:vuelo=-1.;entregar()
	if modo=="pelota":
		ida+=dt*.85
		if ida>1.25:ida=-1.

func visitar(k):
	var a=g.gente.todos[k]
	var p=a.n.position
	if g.house.upper:g.house.travel("Jardín");g.say(k+" · "+g.gente.donde(k));return
	g.wake()
	g.autofocus()
	g.mora.go(p+Vector3(0,0,-1.1),true)
	g.say(k+" · "+g.gente.donde(k))

func cara(k,p,r,mood=0.,known=true):cara_en(self,k,p,r,mood,known)
# La misma cara sirve en cualquier lámina: "on" es quien la está dibujando.
func cara_en(on,k,p,r,mood=0.,known=true):
	var look=g.gente.todos[k].row[5]
	var skin=look.skin if known else "d3c4de"
	var hair=look.hair if known else "b8a5c8"
	var cloth=look.color if known else "cbb8d8"
	var second=look.segundo if known else "d8cbe4"
	var style=look.peinado
	on.dot(p+Vector2(0,r*1.25),r*.95,cloth,.62)
	match style:
		"rodete":on.dot(p+Vector2(0,-r*1.2),r*.42,hair)
		"coletas":for s in [-1,1]:for j in 2:on.dot(p+Vector2(s*r*(1.14+.06*j),r*(-.2+.42*j)),r*(.38-.07*j),hair)
		"cola":for j in 3:on.dot(p+Vector2(r*(.95+.14*j),r*(-.5+.36*j)),r*(.36-.05*j),hair)
		"largo":for s in [-1,1]:for j in 3:on.dot(p+Vector2(s*r*.86,r*(.1+.36*j)),r*.38,hair)
		"trenzas":for s in [-1,1]:for j in 4:on.dot(p+Vector2(s*r*.92,r*(.2+.26*j)),r*.2,hair)
		"afro":for j in 11:on.dot(p+Vector2(cos(PI+j*PI/10.),sin(PI+j*PI/10.)*1.05)*r*1.02,r*.44,hair)
		"rulos":for j in 13:on.dot(p+Vector2(cos(PI*.85+j*PI*1.3/12.),sin(PI*.85+j*PI*1.3/12.))*r*.98,r*.34,hair)
	on.dot(p+Vector2(0,-r*.16),r*1.08,hair)
	on.dot(p+Vector2(0,r*.08),r*.93,skin)
	for i in 5:on.dot(p+Vector2((i-2)*r*.36,-r*(.62-.05*absf(i-2.))),r*.33,hair)
	for x in look.extras:
		match x:
			"gorra","boina","vincha","cocinero","sombrero":
				var tint={"cocinero":"ffffff","sombrero":"f3d08a","vincha":"ffffff"}.get(x,second) if known else "cbb8d8"
				if x=="vincha":on.dot(p+Vector2(0,-r*.62),r*.94,tint,.16)
				elif x=="cocinero":
					for j in 3:on.dot(p+Vector2((j-1)*r*.5,-r*1.35),r*.46,tint)
					on.dot(p+Vector2(0,-r*.92),r*.8,tint,.34)
				else:
					on.dot(p+Vector2(0,-r*.82),r*.98,tint,.46)
					on.dot(p+Vector2(0,-r*.52),r*(1.3 if x=="sombrero" else .78),Color(tint).darkened(.1),.14)
			"moño":for s in [-1,1]:on.dot(p+Vector2(r*(.5+s*.2),-r*.98),r*.24,"ff5f8f" if known else "cbb8d8",.8)
			"auriculares":for s in [-1,1]:on.dot(p+Vector2(s*r*1.05,r*.1),r*.24,"ff6f9a" if known else "cbb8d8",1.3)
			"anteojos":
				for s in [-1,1]:on.draw_arc(on.at(p+Vector2(s*r*.37,r*.1)),r*.29*on.unit,0,TAU,20,Color("6a3f8c"),r*.08*on.unit,true)
			"bigote":for s in [-1,1]:on.dot(p+Vector2(s*r*.17,r*.36),r*.2,hair,.4)
	var blink=.15 if fmod(on.clock+k.length()*.7,3.4)<.12 else 1.
	for s in [-1,1]:
		if mood>.35:on.draw_arc(on.at(p+Vector2(s*r*.36,r*.16)),r*.17*on.unit,PI,TAU,10,Color("462544"),r*.1*on.unit,true)
		else:
			on.dot(p+Vector2(s*r*.36,r*.1),r*.16,"462544",blink*1.25)
			if blink==1.:on.dot(p+Vector2(s*r*.36+r*.05,r*.02),r*.055,"ffffff")
		on.dot(p+Vector2(s*r*.58,r*.36),r*.16,Color("ff7f8e88"),.7)
	on.draw_arc(on.at(p+Vector2(0,r*.32)),r*(.24+.1*mood)*on.unit,.25,PI-.25,14,Color("9e414c"),r*.1*on.unit,true)
func corazon(p,r,c):
	for s in [-1,1]:dot(p+Vector2(s*r*.5,-r*.25),r*.58,c)
	poly([p+Vector2(-r*1.02,0),p+Vector2(r*1.02,0),p+Vector2(0,r*1.15)],c)
func corazones(k,p,r):
	var level=g.gente.nivel(k)
	for i in 3:corazon(p+Vector2((i-1)*r*2.6,0),r,"ff5f86" if i<level else "e6d3ea")
func izquierda(k):
	rect(0,0,54,80,"f3e8ff",6)
	cara(k,Vector2(27,25+1.4*absf(sin(clock*7.))*minf(1.,animo)),14,animo)
	corazones(k,Vector2(27,52),4.)
	rect(5,58,44,4.6,"e6d3ea",2.3)
	var part=g.gente.avance(k)
	if part>.02:rect(5,58,maxf(4.6,44*part),4.6,"ff8fb0",2.3)
	text(g.gente.NIVELES[g.gente.nivel(k)],Vector2(27,71),5.4)
	if g.gente.cumple()==k:icon("Torta de frutillas",Vector2(45,9),14)
func volver_boton():
	rect(2,84,40,15,"e3d3ff",6,true)
	line(Vector2(14,91.5),Vector2(30,91.5),"5a3168",2.2)
	for s in [-1,1]:line(Vector2(14,91.5),Vector2(19,91.5+s*4),"5a3168",2.2)

func pinta():
	match modo:
		"album":pinta_album()
		"ficha":pinta_ficha()
		"menu":
			izquierda(quien)
			for i in 6:
				var r=boton(i)
				var grow=clampf(clock*6.-i*.5,0.,1.)
				var c=r.get_center()
				rect(c.x-r.size.x*.5*grow,c.y-22*grow,r.size.x*grow,44*grow,COLOR[i],7,true)
				if grow<1.:continue
				icon({"Regalar":"Barrilete","Merienda":"Medialuna","Invitar":"Casa","Jugar":"Pelota"}.get(ACCIONES[i],ACCIONES[i]),c+Vector2(0,-5),23)
				text(ACCIONES[i],c+Vector2(0,15),6)
		"temas":
			izquierda(quien)
			rect(58,4,100,28,"ffffff",8,true)
			poly([Vector2(66,30),Vector2(58,37),Vector2(74,30)],"ffffff")
			for i in 4:dot(Vector2(84+i*16,18),4.4 if i<rondas else 2.6,"ffbe4d" if i<rondas else "e6d3ea")
			for i in 3:
				var r=tema(i)
				rect(r.position.x,r.position.y+1.2*sin(clock*3.+i),r.size.x,r.size.y,COLOR[(i*2)%6],8,true)
				icon(temas[i],r.get_center()+Vector2(0,1.2*sin(clock*3.+i)),25)
			volver_boton()
		"cosas":
			izquierda(quien)
			for i in cosas.size():
				var r=objeto(i)
				rect(r.position.x,r.position.y,r.size.x,r.size.y,"fff0d6",5,true)
				if not (vuelo>=0. and cosas[i]==cosa):icon(cosas[i],r.get_center(),18)
				if g.gente.sabidos.get(quien,[]).has(cosas[i]):corazon(r.position+Vector2(20,5),2.4,"ff5f86")
			if cosas.is_empty():
				icon("Mochila",Vector2(108,40),30)
			if vuelo>=0.:
				var from=objeto(cosas.find(cosa)).get_center()
				icon(cosa,from.lerp(Vector2(27,40),smoothstep(0.,1.,vuelo))+Vector2(0,-18*sin(PI*vuelo)),20)
			volver_boton()
		"pelota":
			rect(0,0,160,81,"bfeaff",5)
			rect(0,52,160,29,"9be08a",3)
			cara(quien,Vector2(30,30+1.6*absf(sin(clock*6.))),13,.5 if ida<0. else 0.)
			for i in 6:star(Vector2(54+i*15,8),4.,"ffbe4d" if i<pases else "ffffff")
			var home_now=Vector2(106,60)
			var from=Vector2(38,52)
			var u=clampf(ida if ida>=0. else 1.+ida,0.,1.2)
			var p=from.lerp(home_now,u) if ida>=0. else home_now.lerp(from,u)
			p.y-=74*u*(1.-u) if u<1. else 0.
			if ida>=0.:draw_arc(at(home_now),(9+26*maxf(0.,1.-ida))*unit,0,TAU,50,Color("ffffff") if ida<.62 else Color("ffbe4d"),2.*unit,true)
			ring(p,8+2*golpe,"ff7a94")
			draw_arc(at(p),4.6*unit,clock*5.,clock*5.+PI,16,Color("fff1cd"),2.*unit,true)
			icon("Dedo",home_now+Vector2(12,13+2*sin(clock*6.)),18)
			volver_boton()
func pinta_album():
	var names=g.gente.PERSONAS.keys()
	for i in names.size():
		var k=names[i]
		var r=casilla(i)
		var level=g.gente.nivel(k)
		rect(r.position.x,r.position.y,r.size.x,r.size.y,["efe6f5","dff1ff","dff7d9","ffe3ee"][level],5,level>1)
		cara(k,r.get_center()+Vector2(0,-4.5),7.4,.5 if level>1 else 0.,level>0)
		if level>0:corazones(k,r.get_center()+Vector2(0,12),1.9)
		else:text("?",r.get_center()+Vector2(0,11.5),6)
		if g.gente.cumple()==k:icon("Torta de frutillas",r.position+Vector2(25,6),9)
	rect(97,67,62,32,"ffd257",8,true)
	icon("Torta de frutillas",Vector2(113,83),23)
	text("Fiesta",Vector2(140,83),9)
func pinta_ficha():
	var k=cosa
	var known=g.gente.nivel(k)>0
	rect(0,0,54,80,"f3e8ff",6)
	cara(k,Vector2(27,25),14,.4,known)
	if known:
		corazones(k,Vector2(27,52),4.)
		rect(5,58,44,4.6,"e6d3ea",2.3)
		rect(5,58,maxf(4.6,44*g.gente.avance(k)),4.6,"ff8fb0",2.3)
	text(k if known else "?",Vector2(27,71),7)
	# Gustos descubiertos: los que faltan son una sorpresa.
	var loved=g.gente.PERSONAS[k].gustos+[g.gente.PERSONAS[k].obra]
	for i in 3:
		rect(60+i*33,4,30,30,"fff0d6",6,true)
		if loved[i] in g.gente.sabidos.get(k,[]):icon(loved[i],Vector2(75+i*33,19),21)
		else:text("?",Vector2(75+i*33,19),14,"cbb8d8")
	text(g.gente.PERSONAS[k].rasgo if known else "¡A conocerse!",Vector2(108,42),7.6)
	icon({"Casa":"Casa","Calle":"Calle"}.get(g.gente.donde(k),g.gente.donde(k)),Vector2(76,59),20)
	text(g.gente.donde(k),Vector2(118,59),8)
	rect(60,74,46,24,"c9ecff",7,true)
	icon("Caminar",Vector2(83,86),20)
	rect(111,74,46,24,"d9ccff" if known else "efe6f5",7,known)
	icon("Casa",Vector2(134,86),20)
	volver_boton()
