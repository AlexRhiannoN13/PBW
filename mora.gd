extends RefCounted
# Mora según el diseño oficial (disenos/2d y lámina 4): melena castaña con rodete alto y flores,
# buzo rosa con estrella, short de jean y zapatillas violetas. Mismo esqueleto que siempre.
const Molde=preload("res://molde.gd")
const PIEL="ffbd97"
const PELO="6d3829"
const OJOS="6b4028"
const ALTO=.095
const ABRIGADAS=[3,10]
const CON_SHORT=[0,3,6,10]
static func frente(x,y):
	# Punto de la cara, para apoyar ojos, nariz y pecas.
	return maxf(.345*sqrt(maxf(0.,1.-pow(x/.425,2.)-pow(y/.375,2.))),.05+.275*sqrt(maxf(0.,1.-pow(x/.3,2.)-pow((y+.16)/.21,2.))))
static func sonrisa(m,surface,w,y,big=1.):
	# Media luna abierta pegada a la cara, con dientes y lengua.
	var shape=func(top,bottom,narrow,lift):
		var pts=[]
		for i in 9:
			var x=lerpf(-w,w,i/8.)*narrow
			pts.append(Vector3(x,y+top+.022*pow(i/4.-1.,2.),surface.call(x,y)+lift))
		for i in range(7,0,-1):
			var x=lerpf(-w,w,i/8.)*narrow
			pts.append(Vector3(x,y+top+.022*pow(i/4.-1.,2.)-bottom*(1.-pow(absf(i/4.-1.),2.4)),surface.call(x,y-bottom)+lift))
		return pts
	m.cara(shape.call(0.,.078*big,1.,.007),"8a2f3c")
	# Los dientes ocupan todo el borde de arriba, sin línea oscura encima.
	var teeth=[]
	for i in 9:
		var x=lerpf(-w,w,i/8.)*.9
		teeth.append(Vector3(x,y+.002+.022*pow(i/4.-1.,2.),surface.call(x,y)+.011))
	for i in range(7,0,-1):
		var x=lerpf(-w,w,i/8.)*.9
		teeth.append(Vector3(x,y+.022*pow(i/4.-1.,2.)-.03*big*(1.-pow(absf(i/4.-1.),2.4)),surface.call(x,y-.03)+.011))
	var first=m.norm.size()
	m.cara(teeth,"ffffff")
	for i in range(first,m.norm.size()):m.norm[i]=Vector3(0,.5,.866)
	var tongue=[]
	for i in 10:
		var a=-TAU*i/10.
		tongue.append(Vector3(cos(a)*w*.42,y-.058*big+sin(a)*.014,surface.call(0.,y-.06)+.011))
	m.cara(tongue,"ff8292")
	var lip=[]
	for i in 7:
		var x=lerpf(-w*1.08,w*1.08,i/6.)
		lip.append(Vector3(x,y+.024*pow(i/3.-1.,2.),surface.call(x,y)+.007))
	m.tira(lip,.0042,.0042,"b0525a")
static func pieza(k,skin=PIEL,hair=PELO,eye=OJOS):
	var m=Molde.new()
	var warm=Color(skin).lerp(Color("ff5f6a"),.42).to_html(false)
	var dark=Color(hair).darkened(.16).to_html(false)
	var light=Color(hair).lerp(Color("b8764a"),.26).to_html(false)
	match String(k):
		"Cara":
			m.bola(0,0,0,.85,.75,.69,skin)
			m.bola(0,-.16,.05,.6,.42,.55,skin)
			for s in [-1,1]:
				m.bola(s*.415,-.05,0,.13,.17,.11,skin)
				m.bola(s*.43,-.05,.03,.07,.1,.06,warm)
				m.bola(s*.262,-.13,frente(.262,-.13)-.014,.16,.095,.026,warm,Vector3(.25,s*.72,0))
				for i in 3:m.bola(s*(.21+.04*i),-.105-.018*(i%2),frente(.21+.04*i,-.11)+.004,.014,.014,.01,Color(skin).darkened(.28).to_html(false))
				# Cejas suaves, un poco levantadas.
				var brow=[]
				for i in 4:
					var x=.09+.045*i
					brow.append(Vector3(s*x,.165+.02*sin(i*PI/3.),frente(x,.165)+.012))
				m.tira(brow,.013,.007,dark)
			m.bola(0,-.075,.35,.055,.045,.05,Color(skin).lerp(Color("ff8f7a"),.3).to_html(false))
			# Sonrisa abierta: labio, boca y dientes.
			sonrisa(m,frente,.082,-.142)
		"Ojos":
			for s in [-1,1]:
				var x=.155
				var z=frente(x,0)
				var turn=Vector3(0,s*.42,0)
				m.bola(s*x,0,z-.008,.18,.225,.06,"ffffff",turn)
				m.bola(s*(x-.006),-.004,z+.012,.137,.182,.05,Color(eye).darkened(.25).to_html(false),turn)
				m.bola(s*(x-.006),-.02,z+.02,.108,.13,.046,Color(eye).lightened(.12).to_html(false),turn)
				m.bola(s*(x-.006),0,z+.027,.075,.105,.044,"24161c",turn)
				m.bola(s*(x-.006)-.026,.038,z+.045,.042,.05,.02,"ffffff")
				m.bola(s*(x-.006)+.026,-.036,z+.043,.022,.026,.018,"ffffff")
				var lash=[]
				for i in 5:
					var a=lerpf(2.7,.35,i/4.)
					var px=x-cos(a)*-.09
					lash.append(Vector3(s*px,.02+sin(a)*.088,frente(px,.1)+.022))
				m.tira(lash,.009,.015,"3a2028")
				m.tira([Vector3(s*.235,.055,frente(.235,.055)+.018),Vector3(s*.275,.085,frente(.275,.085)+.012)],.013,.004,"3a2028")
		"Peinado":
			m.bola(0,.1,-.12,.96,.78,.8,hair)
			m.bola(0,-.1,-.2,.86,.72,.56,hair)
			# Flequillo abierto que cae a los dos lados de la cara.
			for s in [-1,1]:
				m.tira([Vector3(s*-.03,.41,.12),Vector3(s*.13,.35,.27),Vector3(s*.27,.24,.27),Vector3(s*.385,.08,.2),Vector3(s*.42,-.1,.15)],.12,.05,hair,.62)
				m.tira([Vector3(s*.02,.42,.08),Vector3(s*.2,.38,.2),Vector3(s*.36,.22,.17),Vector3(s*.45,0,.1),Vector3(s*.47,-.2,.1)],.12,.07,light,.7)
			m.tira([Vector3(.1,.41,.14),Vector3(-.04,.35,.29),Vector3(-.16,.26,.31),Vector3(-.24,.2,.27)],.085,.02,light,.6)
			# Melena ondulada: mechones gruesos que terminan en punta.
			for i in 9:
				var u=(i-4)/4.
				var a=u*1.75
				var x0=sin(a)*.4
				var z0=-cos(a)*.34-.03
				var bend=.055*(1. if i%2 else -1.)
				var pts=[Vector3(x0*.8,.14,z0*.9),Vector3(x0*1.12+bend,-.08,z0*1.1),Vector3(x0*1.2-bend,-.28,z0*1.12),Vector3(x0*1.22+bend,-.47,z0*1.06),Vector3(x0*1.08-bend*.6,-.62+.05*absf(u),z0*.96)]
				m.tira(pts,.17,.02,[hair,light,dark][i%3],.85,8,5)
			for s in [-1,1]:
				m.tira([Vector3(s*.4,.05,.06),Vector3(s*.5,-.13,.1),Vector3(s*.45,-.29,.13),Vector3(s*.5,-.43,.12),Vector3(s*.42,-.55,.13)],.13,.015,light,.85)
			for f in [[Vector3(-.33,.25,.22),.1,"ff9ec7"],[Vector3(-.4,.1,.18),.085,"ffb8d6"],[Vector3(-.22,.36,.2),.075,"ffd3e6"]]:
				m.flor(f[0]+Vector3(-.03,.02,.05),f[1],f[2],"ffd257",Vector3(-.25,-.75,0))
		"Rodete":
			m.bola(0,.47,-.13,.5,.38,.46,hair)
			for i in 6:
				var a=i*TAU/6.
				m.tira([Vector3(cos(a)*.2,.4,-.13+sin(a)*.18),Vector3(cos(a+.7)*.27,.5,-.13+sin(a+.7)*.24),Vector3(cos(a+1.5)*.16,.63,-.13+sin(a+1.5)*.14),Vector3(cos(a+2.2)*.04,.65,-.13+sin(a+2.2)*.03)],.09,.05,[light,hair,dark][i%3],.8)
		"Torso":
			m.tubo(0,.33,0,.085,.13,skin)
			m.bola(0,.15,0,.47,.43,.37,"ff9fc6")
			m.bola(0,.05,0,.48,.22,.39,"ff9fc6")
		"Adorno":
			m.bola(0,.005,0,.485,.1,.4,"f283b2")
			m.bola(0,.29,-.13,.46,.23,.3,"f283b2")
			m.tira([Vector3(-.17,.31,.06),Vector3(-.09,.27,.16),Vector3(0,.25,.185),Vector3(.09,.27,.16),Vector3(.17,.31,.06)],.045,.045,"ffb8d6",.7)
			for s in [-1,1]:
				m.tira([Vector3(s*.06,.25,.19),Vector3(s*.07,.18,.205),Vector3(s*.062,.13,.21)],.011,.011,"ffffff")
			m.estrella(0,.125,.178,.095,"ffd257",.05)
			m.bola(0,.015,.17,.25,.1,.08,"f283b2")
		"Short":
			m.bola(0,-.045,0,.47,.24,.385,"5f8fc9")
			m.bola(0,-.06,.2,.03,.03,.02,"ffd257")
		"Pernera":
			m.tubo(0,-.075,.0,.112,.15,"5f8fc9")
			m.tubo(0,-.15,.0,.119,.035,"a9c8ec")
		"Manga":
			m.tira([Vector3(0,.01,0),Vector3(0,-.09,.005),Vector3(0,-.2,.01),Vector3(0,-.255,.01)],.092,.083,"ff9fc6",1.,12)
			m.bola(0,.01,0,.19,.17,.18,"ff9fc6")
			m.tubo(0,-.262,.01,.073,.05,"ffffff")
		"Brazo","Brazo2":
			var s=-1 if String(k)=="Brazo" else 1
			m.tira([Vector3(0,.03,0),Vector3(0,-.12,0),Vector3(0,-.27,.01)],.068,.052,skin,1.,12)
			m.bola(0,.02,0,.14,.14,.14,skin)
			m.bola(0,-.315,.014,.125,.13,.11,skin)
			for i in 3:m.bola((i-1)*.036,-.372,.022,.042,.075,.05,skin)
			m.bola(-s*.055,-.32,.055,.05,.085,.055,skin,Vector3(-.4,0,0))
		"Pierna","Pierna2":
			m.tira([Vector3(0,.03,0),Vector3(0,-.16,.004),Vector3(0,-.37,0)],.092,.064,skin,1.,12)
			m.tubo(0,-.37,0,.078,.07,"ffffff")
			# Zapatilla: suela, capellada, puntera y cordones.
			m.bola(0,-.48,.04,.21,.05,.35,"ffffff")
			m.bola(0,-.44,.035,.2,.13,.33,"8f5fd8")
			m.bola(0,-.45,.135,.17,.09,.14,"ffffff")
			m.bola(0,-.395,-.02,.165,.12,.19,"8f5fd8")
			for i in 3:m.tira([Vector3(-.05,-.383-.012*i,.065+.034*i),Vector3(0,-.372-.013*i,.07+.034*i),Vector3(.05,-.383-.012*i,.065+.034*i)],.008,.008,"ffffff")
	return m.malla()
static func armar(body):
	body.position.y+=ALTO
	var head=body.get_node("Cabeza")
	for k in ["Cara","Peinado","Ojos"]:cambiar(head.get_node(k))
	nueva(head,"Rodete")
	cambiar(body.get_node("Torso"))
	nueva(body,"Adorno")
	nueva(body,"Short")
	for k in ["Brazo","Brazo2"]:
		cambiar(body.get_node(k))
		nueva(body.get_node(k),"Manga")
	for k in ["Pierna","Pierna2"]:
		cambiar(body.get_node(k))
		nueva(body.get_node(k),"Pernera")
static func cambiar(n):
	n.mesh=pieza(n.name)
	n.material_override=Molde.pintura()
static func nueva(parent,k):
	var n=MeshInstance3D.new()
	n.name=k
	parent.add_child(n)
	cambiar(n)
# Cada conjunto muestra las partes que corresponden: el buzo rosa es el original.
static func ropa(body,kind,color="",hat=false):
	body.get_node("Adorno").visible=kind==0
	body.get_node("Short").visible=kind in CON_SHORT
	body.get_node("Cabeza/Rodete").visible=not hat
	for k in ["Brazo","Brazo2"]:
		var sleeve=body.get_node(k+"/Manga")
		sleeve.visible=kind==0 or kind in ABRIGADAS
		if kind==0 or color=="":sleeve.material_override=Molde.pintura()
		else:
			var cloth=StandardMaterial3D.new()
			cloth.albedo_color=Color(color)
			cloth.roughness=.8
			sleeve.material_override=cloth
	for k in ["Pierna","Pierna2"]:body.get_node(k+"/Pernera").visible=kind in CON_SHORT
