extends RefCounted
# Cinco modelos de casa. Cada uno arma techo y altos; la planta baja habitable es la misma.
const Molde=preload("res://molde.gd")
const MODELOS=["Clásica","Dos pisos","Moderna","Cabaña","Torrecita"]
const ORDEN=[0,1,2,3,4,2,4,0,1,3]
const TEJAS=["b8605a","71618d","3f7f8c","8a5a3c","c97a4a","5f8a5a"]
static func ventana(m,x,y,z,w=.9,h=1.,frame="fff6de",glass="a9e2ee",shutter=""):
	# Mira al frente, hacia -z.
	m.caja(x,y,z,w+.2,h+.2,.12,frame)
	m.caja(x,y,z-.05,w,h,.08,glass)
	m.caja(x,y,z-.1,.06,h,.04,frame)
	m.caja(x,y,z-.1,w,.06,.04,frame)
	if shutter!="":for s in [-1,1]:m.caja(x+s*(w*.5+.28),y,z-.03,.32,h+.12,.08,shutter)
static func cantero(m,x,y,z,w):
	m.caja(x,y,z,w,.2,.28,"a8673f")
	for i in int(w*4.):
		m.bola(x-w*.5+.14+i*.25,y+.16,z,.28,.26,.28,"5fa86a")
		m.bola(x-w*.5+.14+i*.25,y+.3,z-.05,.17,.16,.17,["ff8fb7","ffd257","fff6de"][i%3])
static func alto(kind,parent,w,d,color,tile):
	var m=Molde.new()
	var front=-d*.5
	match kind:
		0:
			m.techo(0,4.42,0,w+.7,1.9,d+.5,tile)
			ventana(m,0,5.05,front-.3,.7,.6)
			m.caja(1.95,5.7,1.,.6,1.8,.66,"ad665d")
			m.caja(1.95,6.62,1.,.76,.16,.82,"fff0ce")
		1:
			m.caja(0,5.55,.35,w-.2,2.3,d-1.,color)
			m.caja(0,4.5,.35,w,.16,d-.8,"fff6de")
			for s in [-1,1]:ventana(m,s*1.55,5.6,front+.82,.95,1.15,"fff6de","a9e2ee",tile)
			ventana(m,0,5.45,front+.82,.9,1.5)
			m.caja(0,4.62,front+.28,2.6,.12,1.1,"fff6de")
			for i in 8:m.caja(-1.2+i*.343,4.95,front-.22,.07,.6,.07,"fff6de")
			m.caja(0,5.28,front-.22,2.6,.09,.12,tile)
			for s in [-1,1]:m.caja(s*1.25,5.28,front+.28,.09,.09,1.1,tile)
			m.techo(0,6.7,.35,w+.5,1.35,d-.5,tile)
		2:
			m.caja(-.9,5.3,.5,w-2.,1.8,d-1.4,"fff6ee")
			m.caja(-.9,6.28,.5,w-1.5,.2,d-.9,tile)
			m.caja(-.9,5.3,front+1.12,w-2.8,1.15,.12,"8fd6e8")
			for i in 4:m.caja(-2.2+i*.86,5.3,front+1.05,.07,1.2,.06,"4a4a62")
			m.caja(2.,4.5,0,1.9,.14,d-.2,"c98354")
			for i in 5:
				m.bola(2.1,4.85,-d*.5+.8+i*1.1,.9,.7,.8,["6fbf72","8fd07a"][i%2])
				m.bola(2.,5.2,-d*.5+.8+i*1.1,.26,.24,.26,["ff8fb7","ffd257","b39cf5"][i%3])
			for i in 6:m.caja(2.,6.1,-d*.5+.6+i*1.,1.9,.09,.12,"c98354")
			for s in [-1,1]:m.caja(2.8,5.3,s*(d*.5-.5),.12,1.7,.12,"c98354")
		3:
			m.techo(0,4.36,0,w+1.1,3.3,d+.7,tile,"c98354")
			for i in 5:m.caja(0,4.7+i*.5,front-.37,w*.86-i*1.05,.07,.05,"a8673f")
			m.tubo(0,5.75,front-.42,.52,.14,"fff6de",Vector3(PI/2,0,0))
			m.tubo(0,5.75,front-.47,.4,.12,"ffe9a8",Vector3(PI/2,0,0))
			m.caja(0,5.75,front-.54,.06,.8,.03,"fff6de")
			m.caja(0,5.75,front-.54,.8,.06,.03,"fff6de")
			m.tubo(-1.8,6.6,1.2,.28,1.7,"8f8a98")
			m.cono(-1.8,7.6,1.2,.42,.35,"5a5568")
		4:
			m.techo(.4,4.42,.3,w-.2,1.5,d+.1,tile)
			m.tubo(-1.75,5.4,front+1.05,1.15,2.6,color)
			m.tubo(-1.75,6.72,front+1.05,1.3,.18,"fff6de")
			m.cono(-1.75,7.85,front+1.05,1.45,2.2,tile)
			m.bola(-1.75,9.,front+1.05,.24,.24,.24,"ffd257")
			m.caja(-1.55,9.3,front+1.05,.44,.26,.04,"ff6f86")
			m.caja(-1.75,9.25,front+1.05,.05,.6,.05,"8a5a3c")
			ventana(m,-1.75,5.6,front-.13,.62,1.05)
			ventana(m,1.,5.,front-.3,.6,.5)
	return m.poner(parent)
# Jardincito, camino, buzón y cerco: distinto según el modelo.
static func frente(kind,parent,w,d,color,tile):
	var m=Molde.new()
	var front=-d*.5
	for s in [-1,1]:
		if kind in [0,4]:
			for i in 4:
				m.caja(s*(1.55+i*.42),.34,front-1.45,.26,.62,.07,"fff6ee")
				m.cono(s*(1.55+i*.42),.74,front-1.45,.13,.2,"fff6ee")
			m.caja(s*2.2,.36,front-1.45,1.7,.09,.05,"fff6ee")
		elif kind in [1,2]:
			for i in 4:m.bola(s*(1.6+i*.42),.32,front-1.45,.56,.6,.5,["5fa86a","74bd76"][i%2])
		else:
			for i in 3:m.tubo(s*(1.6+i*.62),.3,front-1.45,.1,.6,"a8673f")
			for y in [.26,.5]:m.tubo(s*2.2,y,front-1.45,.06,1.6,"c98354",Vector3(0,0,PI/2))
	cantero(m,-1.9 if kind!=4 else 1.9,1.32,front-.24,1.6)
	return m.poner(parent)
