extends "res://tarjeta.gd"
# Plaza: hamacas, subibaja, calesita con sortija, arenero y un escenario con función según la hora.
# Los juegos son lugares como cualquier otro: también los usan los vecinos.
const LUGAR={"Hamacas":Vector3(-26.2,0,29.9),"Subibaja":Vector3(-21.4,0,29.8),"Calesita":Vector3(-14.,0,29.7),"Arenero":Vector3(2.9,0,24.7),"Escenario":Vector3(-9.6,0,30.3)}
const AGENDA=[[9.,13.,"Taller","Barrilete"],[13.,17.,"Títeres","Libros"],[17.,20.5,"Banda","Música"]]
var asientos={}
var hamacas=[]
var tabla
var rueda
var caballos=[]
var castillo
var telon=[]
var modo=""
var angulo=0.
var giro=0.
var veloz=0.
var puntos=0
var sortija=0.
var agarre=0.
var amiga=""
var aviso=0.
var ultimo=0
var tiempo=0.
func setup(game):g=game

func spot(kind,p,face,act,secs,seat=null,lift=0.):
	g.gente.spot(kind,p,face,act,secs)
	var s=g.gente.sitios[kind][-1]
	if seat:
		s.en=seat
		s.alto=lift
	return s

func build():
	var c=g.city
	var h=g.home
	var drum=g.musica.drum
	# Hamacas
	var n=c.prop("Hamacas",LUGAR.Hamacas.x,LUGAR.Hamacas.z,3.2,1.2)
	c.sections.Hamacas=LUGAR.Hamacas+Vector3(0,.055,-1.5)
	for s in [-1,1]:
		for t in [-1,1]:c.b(n,s*1.6,1.3,t*.45,.13,2.75,.13,"ff9d6b").rotation.x=-t*.34
	c.b(n,0,2.6,0,3.4,.14,.14,"ffd257")
	for s in [-1,1]:
		var swing=c.node(n,s*.75,2.58,0)
		for t in [-1,1]:c.b(swing,t*.27,-.98,0,.035,1.95,.035,"8a6fb0")
		c.b(swing,0,-1.95,0,.66,.08,.36,["6fd0ff","ff8fb7"][int(s>0)])
		hamacas.append(swing)
	# Subibaja
	n=c.prop("Subibaja",LUGAR.Subibaja.x,LUGAR.Subibaja.z,3.4,.7)
	c.sections.Subibaja=LUGAR.Subibaja+Vector3(-1.4,.055,-1.)
	c.e(n,0,.3,0,.6,.7,.5,"8fd3b6")
	tabla=c.node(n,0,.62,0)
	c.b(tabla,0,0,0,3.3,.1,.42,"ffd257")
	for s in [-1,1]:
		c.b(tabla,s*1.4,.07,0,.5,.08,.46,"ff8fb7")
		c.b(tabla,s*1.08,.28,0,.05,.4,.3,"8a6fb0")
	# Calesita
	n=c.prop("Calesita",LUGAR.Calesita.x,LUGAR.Calesita.z,3.3,3.3)
	c.sections.Calesita=LUGAR.Calesita+Vector3(0,.055,-2.)
	rueda=c.node(n,0,0,0)
	drum.call(rueda,0,.12,0,3.4,.2,"ff9fbe")
	drum.call(rueda,0,1.5,0,.34,2.7,"fff6de")
	for i in 10:
		var roof=c.node(rueda,0,2.75,0)
		roof.rotation.y=i*TAU/10.
		var slope=c.b(roof,0,.28,.86,1.12,.07,1.85,["ff8fb7","fff6de"][i%2])
		slope.rotation.x=.36
		c.e(roof,0,-.06,1.72,.3,.3,.16,["ffd257","6fd0ff"][i%2])
	c.e(rueda,0,3.35,0,.3,.36,.3,"ffd257")
	for i in 4:
		var arm=c.node(rueda,0,0,0)
		arm.rotation.y=i*PI/2
		c.b(arm,0,1.4,1.22,.05,2.6,.05,"ffd257")
		var horse=c.node(arm,0,.72,1.22)
		var tint=["fff6de","c98354","b39cf5","8fd3b6"][i]
		c.e(horse,0,0,0,.95,.42,.36,tint)
		c.e(horse,.5,.32,0,.3,.5,.26,tint)
		c.e(horse,.64,.5,0,.4,.24,.24,tint)
		c.e(horse,.36,.42,0,.14,.46,.12,"ff8fb7")
		c.e(horse,-.5,.06,0,.24,.4,.14,"ff8fb7")
		c.b(horse,-.02,.21,0,.36,.09,.38,"ff6f86")
		for s in [-1,1]:
			for t in [-1,1]:c.b(horse,s*.3,-.3,t*.11,.11,.36,.1,tint).rotation.z=s*.35
		caballos.append(horse)
	# Arenero
	n=c.prop("Arenero",LUGAR.Arenero.x,LUGAR.Arenero.z,2.3,2.1)
	c.sections.Arenero=LUGAR.Arenero+Vector3(-1.75,.055,0)
	c.b(n,0,.1,0,2.2,.16,2.,"f3dba6")
	for s in [-1,1]:
		c.b(n,0,.16,s*1.03,2.4,.3,.2,"ff9d6b")
		c.b(n,s*1.13,.16,0,.2,.3,2.1,"ffd257")
	for i in 5:c.e(n,-.7+i*.36,.2,.5*sin(i*2.),.5,.2,.46,"efd196")
	castillo=c.node(n,.25,.18,0)
	for s in [-1,1]:
		for t in [-1,1]:
			drum.call(castillo,s*.36,.3,t*.32,.3,.6,"e3bd78")
			c.e(castillo,s*.36,.66,t*.32,.32,.24,.32,"ff9fbe")
	c.b(castillo,0,.24,0,.7,.46,.6,"efcf90")
	drum.call(castillo,0,.6,0,.34,.5,"e3bd78")
	c.b(castillo,0,1.05,0,.03,.5,.03,"8a4f36")
	c.b(castillo,.12,1.2,0,.24,.16,.03,"ff5f86")
	castillo.hide()
	# Escenario
	n=c.prop("Escenario",LUGAR.Escenario.x,LUGAR.Escenario.z,3.1,1.5)
	c.sections.Escenario=LUGAR.Escenario+Vector3(2.35,.055,-1.2)
	c.b(n,0,.2,0,3.1,.4,1.5,"c98354")
	c.b(n,0,1.5,.68,3.1,2.4,.12,"b39cf5")
	for s in [-1,1]:
		c.b(n,s*1.5,1.5,-.55,.14,2.6,.14,"ffd257")
		for i in 4:telon.append(c.e(n,s*(1.38-i*.2),1.45,-.5,.26,2.2,.2,["ff6f86","ff8fa8"][i%2]))
	c.b(n,0,2.78,-.55,3.2,.3,.2,"ffd257")
	for i in 7:c.e(n,-1.35+i*.45,2.78,-.68,.16,.16,.1,"fff6d8")
	var show=[]
	show.append(c.node(n,0,.4,0))
	c.b(show[0],0,.45,0,1.4,.1,.6,"fff0d6")
	for i in 3:c.b(show[0],-.4+i*.4,.75,.02*i,.34,.34,.03,["8fd86f","ffd257","6fd0ff"][i]).rotation.z=PI/4
	show.append(c.node(n,0,.4,0))
	c.b(show[1],0,.6,0,1.5,1.2,.2,"6fd0ff")
	for s in [-1,1]:
		c.e(show[1],s*.36,1.45,0,.4,.4,.36,["ffb34c","ffcf98"][int(s>0)])
		c.e(show[1],s*.36,1.18,0,.36,.34,.3,["66bdbe","dd6390"][int(s>0)])
		for t in [-1,1]:c.e(show[1],s*.36+t*.08,1.5,-.17,.06,.08,.04,"3a2433")
	show.append(c.node(n,0,.4,0))
	for i in 3:
		drum.call(show[2],-.7+i*.7,.3,0,.46,.4,["ff8fb7","ffd257","8fd3b6"][i])
	c.b(show[2],0,.95,-.3,.05,1.1,.05,"5a3f8c")
	c.e(show[2],0,1.5,-.3,.16,.2,.16,"5a3f8c")
	asientos.shows=show
	# Lugares para los vecinos
	for i in 2:spot("hamacas",LUGAR.Hamacas+Vector3([-.75,.75][i],0,-1.1),LUGAR.Hamacas+Vector3([-.75,.75][i],0,-5.),"Sentarse",16.,hamacas[i],-2.5)
	for i in 2:
		spot("subibaja",LUGAR.Subibaja+Vector3([-1.4,1.4][i],0,-.85),LUGAR.Subibaja,"Sentarse",16.,tabla,-.5).lado=[-1.4,1.4][i]
		g.gente.sitios.subibaja[-1].par=1-i
	for i in 4:spot("calesita",LUGAR.Calesita+Vector3(sin(i*PI/2+.4)*2.1,0,cos(i*PI/2+.4)*2.1),LUGAR.Calesita,"Sentarse",20.,caballos[i],-.36)
	for i in 4:spot("funcion",LUGAR.Escenario+Vector3(-2.5+i*1.36,0,-1.95),LUGAR.Escenario,"Mirar",30.)

func funcion():
	for a in AGENDA:
		if g.hour>=a[0] and g.hour<a[1]:return a
	return []
func usa(k):return is_instance_valid(sheet) and active() and modo==k
func ocupado(kind):return g.gente.sitios[kind].any(func(s):return s.de!=null and (not s.de.has("estado") or s.de.estado=="hace"))

# La plaza se mueve aunque Mora no esté jugando.
func tick(dt):
	if g.mora.position.distance_to(LUGAR.Calesita)>48.:return
	tiempo+=dt
	for i in 2:
		var s=g.gente.sitios.hamacas[i]
		if i==0 and usa("Hamacas"):hamacas[0].rotation.x=angulo
		else:hamacas[i].rotation.x=lerpf(hamacas[i].rotation.x,.62*sin(tiempo*2.3+i) if s.de!=null and s.de.get("estado","")=="hace" else 0.,minf(1.,dt*3.))
	if not usa("Subibaja"):tabla.rotation.z=lerpf(tabla.rotation.z,.24*sin(tiempo*2.1) if ocupado("subibaja") else .2,minf(1.,dt*4.))
	var speed=veloz if usa("Calesita") else (.7 if ocupado("calesita") else 0.)
	giro=lerpf(giro,speed,minf(1.,dt*1.5))
	rueda.rotation.y+=giro*dt
	for i in 4:caballos[i].position.y=.78+.16*sin(tiempo*2.6+i*1.6)*minf(1.,giro*2.)
	var now=funcion()
	for i in 3:asientos.shows[i].visible=not now.is_empty() and AGENDA[i]==now
	for i in telon.size():
		var s=-1 if i<4 else 1
		telon[i].position.x=lerpf(telon[i].position.x,s*((1.42-(i%4)*.07) if not now.is_empty() else (1.38-(i%4)*.4)),minf(1.,dt*2.))
	if not now.is_empty():
		for i in 2:asientos.shows[1].rotation.z=.04*sin(tiempo*5.)
		asientos.shows[2].position.y=.4+.05*absf(sin(tiempo*7.))

func use(k):
	if not LUGAR.has(k):return false
	if k=="Arenero":
		g.mora.rotation.y=PI*.5
		castillo.hide()
		g.chef.play("Castillo de arena",func():
			castillo.show()
			g.world.fun=1.
			g.say("¡Un castillo!"))
		return true
	if k=="Escenario":
		var now=funcion()
		if now.is_empty() or now[2]=="Títeres":
			if now.is_empty():
				modo=k
				open_card("Escenario")
			else:g.cuentos.virtual()
		elif now[2]=="Taller":g.obras.craft("Barrilete")
		else:
			modo=k
			g.musica.virtual("Xilófono")
		return true
	modo=k
	puntos=0
	angulo=.12
	veloz=0.
	agarre=0.
	sortija=0.
	aviso=0.
	ultimo=0
	amiga=""
	var kind={"Hamacas":"hamacas","Subibaja":"subibaja","Calesita":"calesita"}[k]
	var s=g.gente.sitios[kind][0]
	if s.de and s.de.has("k"):g.gente.seguir(s.de)
	s.de={"n":g.mora,"k":"Mora"}
	# Quien esté cerca se suma del otro lado.
	var other=g.gente.sitios[kind][1]
	if other.de==null:
		var best=14.
		for a in g.gente.todos.values():
			var d=a.n.position.distance_to(LUGAR[k])
			if d<best and a.estado in ["camina","hace","pasea","sigue"]:best=d;amiga=a.k
		if amiga!="":
			var a=g.gente.todos[amiga]
			g.gente.soltar(a)
			a.plan=[]
			other.de=a
			a.sitio=other
			a.estado="camina"
			g.gente.ir(a,other.p)
	elif other.de.has("k"):amiga=other.de.k
	open_card(k)
	g.mora.path.clear()
	g.mora.pose("Sentarse",999.)
	g.yaw=PI-.5
	g.pitch=.36
	g.radius=13. if k=="Calesita" else 11.
	g.sight.keep=g.home.items[k]
	return true
func foco():return (LUGAR[modo]*.5+g.mora.position*.5)+Vector3(0,.3,0) if modo!="Escenario" else null
func closed():
	g.sight.keep=null
	if modo in ["Hamacas","Subibaja","Calesita"]:
		var kind=modo.to_lower()
		g.gente.sitios[kind][0].de=null
		g.mora.position=g.city.sections[modo]
		g.mora.body.rotation=Vector3.ZERO
		g.mora.pose("",0)
		if amiga!="" and puntos>=5:g.gente.sumar(amiga,3)
		if puntos>=5:g.world.fun=1.
	modo=""
	g.autofocus()
# "manos": giro de los brazos, para agarrarse de lo que haya.
func sentada(seat,local,lift,manos=Vector3(-1.5,0,.3)):
	g.mora.global_position=seat.to_global(local)+Vector3(0,lift,0)
	for i in 2:
		g.mora.limbs[2+i].rotation.x=-1.35
		g.mora.limbs[i].rotation=Vector3(manos.x,0,(1 if i else -1)*manos.z)

func toca(p,_id):
	match modo:
		"Hamacas":
			# Empujar cuando vuelve: a tiempo sube más, a destiempo igual se mece.
			if veloz>0. and absf(angulo)<.6:veloz+=.55;puntos+=1
			else:veloz+=signf(veloz if veloz!=0. else 1.)*.2
			burst(p,6)
			g.sound.play("madera")
			if puntos==8:festejo()
		"Subibaja":
			if angulo<-.1 and aviso<=0.:
				veloz=2.2
				aviso=.5
				puntos+=1
				g.sound.play("madera")
				burst(p,8)
				if puntos==8:festejo()
		"Calesita":
			if veloz<.6:veloz=1.
			var d=absf(sortija-1.)
			if sortija>.68 and sortija<1.3 and agarre<=0.:
				agarre=1.
				puntos+=1
				g.sound.play("timbre")
				burst(Vector2(118,38),16,["ffd257","fff6c8"])
				veloz=minf(1.8,veloz+.15)
				if puntos==5:festejo()
			else:g.sound.play("clic")
func festejo():
	g.world.fun=1.
	g.sound.play("timbre")
	for i in 7:burst(Vector2(randf()*160,randf()*60),9)
func late(dt):
	match modo:
		"Hamacas":
			veloz-=angulo*5.*dt
			veloz*=1.-.12*dt
			veloz=clampf(veloz,-2.4,2.4)
			angulo=clampf(angulo+veloz*dt,-1.05,1.05)
			sentada(hamacas[0],Vector3(0,-1.95,0),-.03,Vector3(-2.75,0,.34))
			g.mora.rotation=Vector3(0,PI,0)
			g.mora.body.rotation.x=-angulo*.6
		"Subibaja":
			aviso=maxf(0.,aviso-dt)
			veloz-=2.6*dt
			angulo=clampf(angulo+veloz*dt,-.27,.27)
			if angulo<=-.27:veloz=0.
			if angulo>=.27:veloz=minf(veloz,-.2)
			tabla.rotation.z=-angulo
			sentada(tabla,Vector3(-1.4,.1,0),-.04)
			g.mora.rotation.y=PI*.5
		"Calesita":
			agarre=maxf(0.,agarre-dt)
			if veloz>0.:sortija=fmod(sortija+dt*(.42+.12*puntos*.3),2.)
			sentada(caballos[0],Vector3(0,.25,0),-.03)
			g.mora.rotation.y=caballos[0].global_rotation.y+PI*.5
			if agarre>0.:g.mora.limbs[1].rotation=Vector3(0,0,2.6)
func pinta():
	match modo:
		"Hamacas":
			rect(0,0,160,80,"bfeaff",6)
			rect(0,64,160,16,"9be08a",4)
			line(Vector2(50,6),Vector2(110,6),"ffd257",3)
			for s in [-1,1]:line(Vector2(80+s*30,6),Vector2(80+s*42,70),"ff9d6b",3)
			var d=Vector2(sin(angulo),cos(angulo))*48
			var at_seat=Vector2(80,6)+d
			line(Vector2(80,6),at_seat,"8a6fb0",1.2)
			icon("Mora",at_seat+Vector2(0,-3),26)
			if veloz>0. and absf(angulo)<.6:draw_arc(at(Vector2(80,54)),(18+2*sin(clock*12.))*unit,0,TAU,40,Color("ffbe4d"),2*unit,true)
			icon("Dedo",Vector2(104,62+2*sin(clock*6.)),18)
			estrellas(8)
		"Subibaja":
			rect(0,0,160,80,"bfeaff",6)
			rect(0,64,160,16,"9be08a",4)
			poly([Vector2(72,66),Vector2(88,66),Vector2(80,48)],"8fd3b6")
			var d=Vector2(cos(angulo*1.6),-sin(angulo*1.6))*46
			line(Vector2(80,48)-Vector2(d.x,-d.y),Vector2(80,48)+Vector2(d.x,-d.y),"ffd257",4)
			icon("Mora",Vector2(80,48)-Vector2(d.x,-d.y)+Vector2(0,-12),24)
			if amiga!="":g.amigos.cara_en(self,amiga,Vector2(80,48)+Vector2(d.x,-d.y)+Vector2(0,-14),9.,.6)
			else:icon("Luma",Vector2(80,48)+Vector2(d.x,-d.y)+Vector2(0,-10),20)
			if angulo<-.1 and aviso<=0.:
				draw_arc(at(Vector2(34,62)),(14+2*sin(clock*12.))*unit,0,TAU,40,Color("ffbe4d"),2*unit,true)
				icon("Dedo",Vector2(40,70+2*sin(clock*6.)),18)
			estrellas(8)
		"Calesita":
			rect(0,0,160,80,"ffe9f3",6)
			for i in 4:
				var x=fmod(i*40.+rueda.rotation.y*30.,160.)
				line(Vector2(x,8),Vector2(x,72),"ffd257",1.4)
				dot(Vector2(x,46+5*sin(clock*2.6+i)),9,["fff6de","c98354","b39cf5","8fd3b6"][i],.6)
			for i in 10:poly([Vector2(i*16,0),Vector2(i*16+16,0),Vector2(i*16+8,12)],["ff8fb7","ffd257"][i%2])
			icon("Mora",Vector2(80,40),28)
			var x=lerpf(-6,118,sortija) if sortija<=1. else lerpf(118,166,sortija-1.)
			if veloz>0. and agarre<=0.:
				line(Vector2(x,14),Vector2(x,28),"8a6fb0",1.4)
				draw_arc(at(Vector2(x,36)),8*unit,0,TAU,30,Color("ffbe4d"),3*unit,true)
			draw_arc(at(Vector2(118,36)),13*unit,0,TAU,40,Color("ffffff"),2.*unit,true)
			icon("Dedo",Vector2(124,54+2*sin(clock*6.)),18)
			estrellas(5)
		"Escenario":
			for i in 3:
				rect(4+i*53,8,47,70,["d9f4cf","ffe3ee","fff0b8"][i],7,true)
				icon(AGENDA[i][3],Vector2(27.5+i*53,34),28)
				text(str(int(AGENDA[i][0]))+" a "+str(int(AGENDA[i][1])),Vector2(27.5+i*53,64),8)
func estrellas(n):
	for i in n:star(Vector2(80+(i-(n-1)*.5)*14,90),5,"ffbe4d" if i<puntos else "e6d3ea")
func save():return castillo.visible
func restore(d):castillo.visible=d==true
