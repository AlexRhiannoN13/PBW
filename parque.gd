extends RefCounted
# Piezas del parque y de la calle: animales, rodados, glorieta, laguna y picnic. Usa el mismo taller que las casas.
const V=preload("res://viviendas.gd")
const PERROS=[["d99a55","fff0d8"],["fff6ea","8a5a3c"],["4a4352","f3e6d6"],["b5703f","ffdcb0"]]
static func perro(parent,i):
	return V.pieza(parent,"perro_%d"%i,func():
		V.empezar(V.MORA)
		var a=PERROS[i][0]
		var b=PERROS[i][1]
		var m=V.m
		m.bola(0,.34,-.02,.34,.33,.58,a)
		m.bola(0,.3,.16,.27,.27,.26,b)
		m.bola(0,.62,.3,.38,.36,.36,a)
		m.bola(0,.55,.48,.22,.17,.2,b)
		m.bola(0,.6,.58,.09,.07,.06,"3a2c38")
		m.bolita(0,.47,.53,.08,.05,.08,"ff8fa8")
		for s in [-1,1]:
			m.bola(s*.2,.6,.26,.11,.3,.18,b if i!=1 else "8a5a3c",Vector3(0,0,s*.3))
			m.bola(s*.09,.67,.46,.075,.09,.05,"3a2c38")
			m.bolita(s*.075,.69,.485,.028,.03,.02,"ffffff")
			for t in [-1,1]:
				m.tubo(s*.11,.13,t*.17,.055,.26,a)
				m.bola(s*.11,.04,t*.17+.02,.14,.09,.17,b)
		m.tubo(0,.47,.2,.17,.06,["ff6fae","5fc4b0","ffc24a","a57be8"][i])
		m.bolita(0,.42,.37,.08,.09,.04,"ffd257")
		m.tira([Vector3(0,.42,-.28),Vector3(0,.58,-.4),Vector3(0,.72,-.36)],.05,.03,a,1.,6,4))
static func gatito(parent,c="ffb765"):
	return V.pieza(parent,"gatito",func():
		V.empezar(V.MORA)
		var m=V.m
		m.bola(0,.27,0,.28,.3,.42,c)
		m.bola(0,.5,.2,.34,.3,.3,c)
		m.bola(0,.44,.33,.15,.1,.08,"fff3e2")
		m.bolita(0,.48,.375,.045,.035,.03,"ff8fa8")
		for s in [-1,1]:
			m.cono(s*.11,.67,.18,.075,.16,c)
			m.bola(s*.08,.53,.335,.06,.085,.04,"3a2c38")
			for t in [-1,1]:m.bola(s*.08,.07,t*.13,.1,.16,.12,"fff3e2")
		m.tira([Vector3(0,.3,-.2),Vector3(.05,.45,-.34),Vector3(0,.66,-.32)],.045,.035,c,1.,6,4))
static func pato(parent,i):
	return V.pieza(parent,"pato_%d"%i,func():
		V.empezar(V.MORA)
		var c=["fffaf0","ffd95a"][i]
		var m=V.m
		m.bola(0,.14,0,.34,.27,.5,c)
		m.bola(0,.37,.2,.24,.24,.23,c)
		m.bola(0,.34,.34,.13,.05,.13,"ff9a3c")
		m.cono(0,.24,-.27,.1,.2,c,Vector3(-1.1,0,0))
		for s in [-1,1]:
			m.bola(s*.16,.17,-.02,.09,.19,.34,Color(c).darkened(.07).to_html(false))
			m.bolita(s*.07,.41,.295,.045,.05,.03,"3a2c38"))
static func monopatin(parent,c):
	return V.pieza(parent,"monopatin_"+c,func():
		V.empezar(V.MORA)
		var m=V.m
		m.caja(0,.13,0,.2,.05,.86,c)
		for z in [-.42,.44]:m.tubo(0,.09,z,.09,.07,"4a4352",Vector3(0,0,PI/2))
		m.barra(Vector3(0,.13,.42),Vector3(0,1.,.34),.03,"e8e4f0")
		m.barra(Vector3(-.25,1.,.34),Vector3(.25,1.,.34),.032,"4a4352"))
static func bicicleta(parent,c):
	return V.pieza(parent,"bicicleta_"+c,func():
		V.empezar(V.MORA)
		V.bici(0,0,c))
static func cucurucho(parent):
	return V.pieza(parent,"cucurucho",func():
		V.empezar(V.MORA)
		V.m.cono(0,.2,0,.15,.4,"e8a552",Vector3(PI,0,0)))
static func sendero(m,points):
	for i in points.size():
		var p=points[i]
		m.bola(p.x+.12*sin(i*3.),.015,p.y+.1*cos(i*5.),1.05,.07,.8,["ecd2bd","f4dfcc","e6c7b0"][i%3],Vector3(0,i*1.3,0))
static func orilla(a):return Vector3(-46.+cos(a)*(7.+.45*sin(a*3.)),0,28.+sin(a)*(4.6+.35*cos(a*4.)))
static func armar_laguna():
	V.empezar(V.MORA)
	var m=V.m
	var water=[]
	for i in 40:water.append(orilla(-TAU*i/40.)+Vector3(0,.022,0))
	for i in range(1,39):m.cara([water[0],water[i+1],water[i]],"6fd3ec")
	for i in 9:m.bola(-51.+i*1.3+(1.5 if i>3 else 0.),.026,26.3+(i%3)*1.6,.9,.012,.25,"c9f3fb")
	for i in 46:
		var a=TAU*i/46.
		var p=orilla(a)
		if absf(p.x+46.)<1.35:continue
		m.bola(p.x,.1,p.z,.62+.12*sin(i*2.),.34,.5,["d8ccd6","c6b8c6","e8dde2"][i%3],Vector3(0,i,0))
		if i%4==0:for j in 4:m.barra(Vector3(p.x+.1*j,.1,p.z),Vector3(p.x+.16*j+.05,.95+.15*(j%2),p.z+.05*j),.025,"5fa84f")
		if i%5==1:V.mata(p.x,.22,p.z+(.35 if p.z>28. else -.35),.7,V.VIOLETAS if i%2 else V.ROSAS)
	for q in [[-50.5,29.5],[-49.,25.8],[-42.3,29.8],[-41.,26.6]]:
		m.bola(q[0],.04,q[1],.72,.04,.6,"6fbf5c")
		m.bola(q[0]+.1,.1,q[1],.24,.17,.24,"ff9ecb")
# Puente curvo: se cruza caminando.
static func armar_puente():
	V.empezar(V.MORA)
	var m=V.m
	for i in 22:
		var z=22.9+i*.485
		m.caja(-46.,.035,z,2.3,.05,.44,["b9753f","c9854b"][i%2])
	for s in [-1,1]:
		var rail=[]
		for i in 9:
			var u=i/8.
			var p=Vector3(-46.+s*1.18,.82+.42*sin(u*PI),22.8+u*10.4)
			rail.append(p)
			m.caja(p.x,p.y*.5,p.z,.13,p.y,.13,"a8643a")
			m.bola(p.x,p.y+.08,p.z,.2,.2,.2,"fff6ea")
		m.tira(rail,.07,.07,"fff6ea",1.,6,4)
		for i in 8:V.l.bolita(rail[i].x,rail[i].y-.18,(rail[i].z+rail[i+1].z)*.5,.12,.14,.12,"fff0a8")
static func armar_glorieta():
	V.empezar(V.MORA)
	var m=V.m
	var gx=-42.
	var gz=48.
	m.tubo(gx,.03,gz,3.1,.06,"f3e0cc")
	m.tubo(gx,.045,gz,2.8,.06,"e7c9ae")
	for i in 8:
		var a=TAU*(i+.5)/8.
		var p=Vector3(gx+cos(a)*2.75,0,gz+sin(a)*2.75)
		m.caja(p.x,1.45,p.z,.17,2.9,.17,"fff6ea",Vector3(0,-a,0))
		V.choca(p.x,p.z,.2,.2)
		V.mata(p.x,2.65,p.z,.5,V.ROSAS if i%2 else V.VIOLETAS)
		for j in 5:m.bolita(p.x+.1*sin(j*2.),2.3-j*.42,p.z+.1*cos(j*2.),.24,.3,.24,V.VERDES[j%4])
		m.barra(Vector3(gx+cos(a)*3.25,2.85,gz+sin(a)*3.25),Vector3(gx,4.3,gz),.06,"7a55a8")
		V.l.bolita(gx+cos(a)*2.3,2.55,gz+sin(a)*2.3,.15,.17,.15,"fff0a8")
	m.cono(gx,3.58,gz,3.35,1.5,"a57be8")
	m.cono(gx,4.35,gz,1.2,.75,"b996f0")
	m.bola(gx,4.8,gz,.24,.3,.24,"ffd257")
static func armar_picnic(r):
	V.empezar(V.MORA)
	var m=V.m
	if true:
		m.caja(r[0],.03,r[1],2.6,.04,2.,"fff6ea")
		for i in 5:
			m.caja(r[0]-1.04+i*.52,.045,r[1],.2,.03,2.,r[2])
			if i<4:m.caja(r[0],.05,r[1]-.75+i*.5,2.6,.025,.16,r[2])
		m.caja(r[0],.2,r[1]-.4,.62,.32,.42,"c98a4a")
		m.tira([Vector3(r[0]-.26,.36,r[1]-.4),Vector3(r[0],.66,r[1]-.4),Vector3(r[0]+.26,.36,r[1]-.4)],.03,.03,"a8643a",1.,6,4)
		m.tubo(r[0]+.1,.08,r[1]+.35,.3,.03,"ffffff")
		for i in 3:m.bola(r[0]+.02+i*.1,.15,r[1]+.35,.16,.14,.16,["ff5f50","ffd257","8fd04f"][i])
		V.choca(r[0],r[1]-.3,.7,.6)
static func armar_sendero():
	V.empezar(V.MORA)
	var m=V.m
	var path=[]
	for i in 12:path.append(Vector2(-46.,36.5+i*.0))
	path=[]
	for i in 11:path.append(Vector2(-45.6+.35*i,36.6+i*.86))
	for i in 12:path.append(Vector2(-47.+.9*i*.0-i*.62,37.+i*.55))
	for i in 13:path.append(Vector2(-39.+i*.75,47.2-.18*i))
	sendero(m,path)
static func armar_cantero():
	V.empezar(V.MORA)
	var m=V.m
	for i in 9:
		var a=TAU*i/9.
		m.bola(cos(a)*1.15,.1,sin(a)*.85,.45,.26,.36,"e8d6cb")
	V.hortensia(-.4,0,.48,V.ROSAS)
	V.hortensia(.45,.05,.42,V.VIOLETAS)
	V.lavanda(0,.45,6)
static func armar_cancha():
	V.empezar(V.MORA)
	var m=V.m
	for x in [-57.5,-36.5]:
		for s in [-1,1]:
			m.barra(Vector3(x,0,61.+s*1.5),Vector3(x,1.7,61.+s*1.5),.07,"fffaf2")
			V.choca(x,61.+s*1.5,.2,.2)
		m.barra(Vector3(x,1.7,59.5),Vector3(x,1.7,62.5),.07,"fffaf2")
	m.caja(-47.,.0,61.,22.,.03,7.,"a4dc7c")
	for x in [-57.9,-47.,-36.1]:m.caja(x,.02,61.,.12,.02,7.,"fffaf2")
	for z in [57.5,64.5]:m.caja(-47.,.02,z,21.9,.02,.12,"fffaf2")
# Cada cosa del parque es un objeto aparte: así, si algo tapa a Mora, se aparta solo eso.
static func parque(parent):
	var solid=[]
	for r in [["laguna",armar_laguna],["puente",armar_puente],["glorieta",armar_glorieta],["picnic_1",armar_picnic.bind([-54.5,43.,"ff8fb7"])],["picnic_2",armar_picnic.bind([-30.,45.,"8fbdf5"])],["sendero",armar_sendero],["cancha",armar_cancha]]:
		var n=Node3D.new()
		parent.add_child(n)
		solid+=V.pieza(n,"parque_"+r[0],r[1])
	for q in [[-37.,40.5],[-49.,51.5],[-35.5,53.],[-57.5,37.5],[-26.5,40.],[-57.,25.],[-36.,32.]]:
		var n=Node3D.new()
		parent.add_child(n)
		n.position=Vector3(q[0],0,q[1])
		V.pieza(n,"parque_cantero",armar_cantero)
		solid.append([q[0],q[1],2.2,1.6])
	return solid
static func extras(bin):
	for i in 4:perro(bin,i)
	for i in 2:pato(bin,i)
	gatito(bin)
	cucurucho(bin)
	for c in ["ff6fae","6fb4f0"]:monopatin(bin,c)
	for c in ["a566cf","5fc4b0"]:bicicleta(bin,c)
	parque(bin)
