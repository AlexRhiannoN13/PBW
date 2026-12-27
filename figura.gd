extends RefCounted
# Personajes de la ciudad. Cada uno es una receta: piel, pelo, peinado, ropa y accesorios.
# Queda en siete mallas articuladas: cuerpo, cabeza, ojos, dos brazos y dos piernas.
const Molde=preload("res://molde.gd")
const PIEL=["ffd9b8","f2b98a","d9935f","a9683f","7d4a30"]
const PELO={"castaño":"5b3524","negro":"2d2230","rubio":"e8b45a","colorado":"b5532f","canoso":"d9d4dc","rosa":"e87fae"}
const PEINADOS=["largo","rulos","coletas","corto","rodete","cola","afro","trenzas","calvo"]
const ROPAS=["remera","vestido","jardinero","buzo","delantal","camisa"]
# piel, pelo, peinado, ropa, color, segundo color, talla, extras
const RECETAS={
	"Nina":[1,"castaño","coletas","vestido","ff8fb7","fff6de",.86,["moño"]],
	"Leo":[2,"negro","corto","remera","4fa8e8","ffd257",.84,["gorra"]],
	"Sol":[1,"rubio","cola","vestido","ffb03a","ff7f96",.9,["moño"]],
	"Alma":[0,"castaño","largo","buzo","b98ae0","fff6de",.96,["anteojos","mochila"]],
	"Teo":[3,"negro","rulos","jardinero","4fb8a5","ffd257",.88,["anteojos"]],
	"Iris":[2,"colorado","rodete","jardinero","6fbf72","fff0c8",1.06,["sombrero"]],
	"Dante":[1,"castaño","corto","remera","ff6f5f","ffffff",.94,["vincha"]],
	"Uma":[4,"negro","afro","buzo","ffc24a","8f6fd8",.86,["moño"]],
	"Ciro":[1,"negro","corto","delantal","ffffff","ff8a5c",1.1,["cocinero","bigote"]],
	"Ana":[0,"rosa","largo","remera","6f7fe0","ffd257",1.02,["boina"]],
	"Max":[2,"castaño","corto","buzo","5a6fd0","dfe8ff",.85,["mochila"]],
	"Inés":[3,"negro","rulos","vestido","9a5fd0","ffd257",1.04,["auriculares"]],
	"Paz":[0,"canoso","rodete","camisa","7fc4b8","c98fb0",1.,["anteojos","chal"]],
	"Vera":[2,"castaño","cola","delantal","fff6fb","8f5fd0",1.02,["gorra"]],
	"Otto":[0,"rubio","corto","delantal","fff6fb","8f5fd0",1.12,["gorra","bigote"]],
	"Mía":[4,"negro","trenzas","delantal","fff6fb","8f5fd0",1.,["gorra"]],
	"Tito":[1,"negro","corto","delantal","fff6fb","8f5fd0",1.08,["gorra"]],
	"Lola":[1,"colorado","coletas","delantal","fff0f6","ff7fae",1.,["gorra"]],
	"Ada":[3,"negro","rodete","camisa","ffffff","5fc4b0",1.04,["anteojos","cruz"]],
	"Bruno":[2,"castaño","corto","delantal","fff6e6","9a6240",1.12,["boina","bigote"]],
	"Cartera":[1,"rubio","cola","camisa","579fd7","ffd257",1.02,["gorra","mochila"]]}
static func receta(k,seed_now=0):
	if RECETAS.has(k):return RECETAS[k]
	# Paseantes: combinaciones estables a partir de un número.
	var r=RandomNumberGenerator.new()
	r.seed=hash(k)+seed_now
	var tones=["ff8fb7","4fa8e8","ffc24a","6fbf72","b98ae0","ff8a5c","5fc4b0","f4f0ff","5a6fd0"]
	var hats=[[],["gorra"],["moño"],["anteojos"],["vincha"],["boina"],["auriculares"],["mochila"]]
	return [r.randi()%5,["castaño","negro","rubio","colorado","negro","castaño"][r.randi()%6],PEINADOS[r.randi()%8],ROPAS[[0,1,2,3,5][r.randi()%5]],tones[r.randi()%9],tones[r.randi()%9],[.84,.92,1.,1.06,1.12][r.randi()%5],hats[r.randi()%8]]

static func rizo(m,x,y,z,r,c):m.bola(x,y,z,r,r,r,c)
static func pelo(m,style,c,hat):
	var light=Color(c).lightened(.1).to_html(false)
	if style=="calvo":return
	# Casco y flequillo.
	if style=="afro":
		m.bola(0,.36,-.1,1.24,1.12,1.02,c)
		for i in 9:
			var a=i*TAU/9.
			rizo(m,cos(a)*.52,.36+sin(a)*.42,-.02,.34,c if i%2 else light)
	else:m.bola(0,.2,-.1,.98,.86,.88,c)
	if not hat:
		for i in 5:
			var x=(i-2)*.155
			m.bola(x,.32-absf(i-2.)*.035,.29,.26,.24,.2,c if i%2 else light,Vector3(0,0,-(i-2)*.24))
	match style:
		"largo":
			for s in [-1,1]:
				for j in 5:m.bola(s*(.42+.03*sin(j*2.)),.1-j*.15,-.08+.02*j,.27,.27,.3,c if j%2 else light)
			for j in 4:m.bola(0,.02-j*.17,-.38,.76-j*.05,.34,.3,c if j%2 else light)
		"rulos":
			for i in 14:
				var a=i*2.4
				rizo(m,cos(a)*.44,.22+.3*sin(i*1.7),-.12+sin(a)*.32-.06,.32,c if i%3 else light)
			for s in [-1,1]:for j in 3:rizo(m,s*.46,.06-j*.17,-.06,.28,c if j%2 else light)
		"coletas":
			for s in [-1,1]:
				m.bola(s*.5,.4,-.12,.14,.14,.14,"ff7fae")
				for j in 3:m.bola(s*(.62+.03*j),.36-j*.17,-.12,.32-.05*j,.32,.3-.04*j,c if j%2 else light)
		"cola":
			m.bola(0,.42,-.5,.16,.16,.12,"ff7fae")
			for j in 4:m.bola(0,.34-j*.17,-.6-.03*sin(j*1.5),.36-.05*j,.32,.28,c if j%2 else light)
		"rodete":
			m.bola(0,.62,-.2,.42,.38,.4,c)
			m.bola(0,.47,-.18,.3,.1,.3,light)
		"trenzas":
			for s in [-1,1]:
				for j in 5:m.bola(s*.44,.04-j*.13,.06,.17,.16,.17,c if j%2 else light)
				m.bola(s*.44,-.62,.06,.13,.1,.13,"ffd257")
		"corto":
			for i in 5:m.bola((i-2)*.17,.56,-.02-.04*(i%2),.26,.22,.36,c if i%2 else light)
			for s in [-1,1]:m.bola(s*.43,.12,-.02,.14,.3,.3,c)

static func armar(parent,k,seed_now=0):
	var r=receta(k,seed_now)
	var skin=PIEL[r[0]]
	var hair=PELO[r[1]]
	var style=r[2]
	var wear=r[3]
	var one=r[4]
	var two=r[5]
	var extra=r[7]
	var dark=Color(one).darkened(.14).to_html(false)
	var hat=["gorra","sombrero","cocinero","boina"].any(func(x):return x in extra)
	var m=Molde.new()
	# Cuerpo
	m.bola(0,.86,0,.6,.72,.44,one)
	m.tubo(0,1.13,0,.11,.14,skin)
	match wear:
		"remera":
			m.bola(0,.66,0,.6,.34,.46,two)
			m.bola(0,.96,.2,.2,.18,.08,two)
		"vestido":
			m.cono(0,.78,0,.47,.86,one)
			for i in 10:m.bola(.42*cos(i*TAU/10.),.42,.42*sin(i*TAU/10.),.24,.12,.24,two)
			m.tubo(0,.84,0,.29,.08,two)
			for s in [-1,1]:m.bola(s*.1,1.08,.17,.2,.1,.12,two)
		"jardinero":
			m.bola(0,.96,0,.58,.5,.42,two)
			m.bola(0,.7,0,.64,.5,.48,one)
			m.caja(0,.92,.2,.34,.3,.08,one)
			for s in [-1,1]:
				m.caja(s*.15,1.07,.15,.07,.24,.05,one,Vector3(-.3,0,0))
				m.bola(s*.13,1.02,.25,.06,.06,.04,"ffd257")
			m.caja(0,.86,.25,.16,.12,.03,dark)
		"buzo":
			m.bola(0,1.1,-.12,.52,.24,.34,dark)
			m.caja(0,.76,.2,.32,.16,.08,dark)
			for s in [-1,1]:m.caja(s*.06,1.,.21,.025,.18,.025,"ffffff")
			m.tubo(0,.58,0,.26,.08,dark)
		"delantal":
			m.bola(0,.8,.05,.62,.66,.42,two)
			m.caja(0,1.02,.18,.32,.2,.08,two)
			m.caja(0,.76,.26,.2,.12,.03,Color(two).lightened(.18).to_html(false))
			for s in [-1,1]:m.caja(s*.14,1.12,.13,.05,.16,.05,two)
		"camisa":
			m.bola(0,.62,0,.58,.32,.45,two)
			for s in [-1,1]:m.bola(s*.09,1.1,.16,.17,.09,.12,"ffffff")
			for i in 3:m.bola(0,1.-i*.12,.215,.045,.045,.03,"ffffff")
	if "mochila" in extra:
		m.bola(0,.9,-.3,.5,.56,.32,two)
		m.bola(0,.78,-.44,.32,.24,.14,Color(two).darkened(.1).to_html(false))
		for s in [-1,1]:m.caja(s*.19,1.,.13,.07,.4,.1,two)
	if "chal" in extra:m.bola(0,1.04,0,.7,.26,.52,two)
	if "cruz" in extra:
		m.caja(.14,.96,.21,.12,.04,.03,"ff5f70")
		m.caja(.14,.96,.21,.04,.12,.03,"ff5f70")
	var body=m.poner(parent)
	# Cabeza: gira y asiente al conversar.
	var head=Node3D.new()
	parent.add_child(head)
	head.position=Vector3(0,1.24,0)
	m=Molde.new()
	m.bola(0,.2,0,.86,.8,.76,skin)
	for s in [-1,1]:
		m.bola(s*.42,.16,0,.14,.18,.12,skin)
		m.bola(s*.25,.06,.315,.17,.1,.06,"ff9c93")
	pelo(m,style,hair,hat)
	m.bola(0,.12,.39,.08,.07,.07,Color(skin).darkened(.08).to_html(false))
	preload("res://sonrisa.gd").sonrisa(m,func(x,y):return .38*sqrt(maxf(0.,1.-pow(x/.43,2.)-pow((y-.2)/.4,2.))),.075,.045,.85)
	for s in [-1,1]:m.caja(s*.17,.36,.345,.15,.03,.03,hair,Vector3(0,s*.35,-s*.12))
	for x in extra:
		match x:
			"moño":
				for s in [-1,1]:m.bola(s*.11+.22,.62,.1,.2,.17,.1,"ff5f8f",Vector3(0,0,s*.35))
				m.bola(.22,.62,.12,.09,.09,.1,"ffd257")
			"gorra":
				m.bola(0,.36,-.06,1.,.66,.92,two)
				m.bola(0,.38,.4,.66,.1,.44,Color(two).darkened(.12).to_html(false))
				m.bola(0,.52,.36,.2,.17,.06,"ffffff")
			"sombrero":
				m.tubo(0,.44,-.04,.72,.05,"f3d08a")
				m.bola(0,.52,-.06,.86,.54,.8,"f3d08a")
				m.tubo(0,.5,-.06,.43,.09,"ff8a5c")
			"cocinero":
				m.tubo(0,.58,-.04,.36,.3,"ffffff")
				for i in 6:m.bola(.24*cos(i*TAU/6.),.8,.24*sin(i*TAU/6.)-.04,.4,.34,.4,"ffffff")
			"boina":
				m.bola(.08,.52,-.06,1.02,.34,.96,two,Vector3(0,0,-.14))
				m.bola(.1,.7,-.06,.08,.1,.08,two)
			"vincha":m.tubo(0,.38,-.04,.45,.09,"ffffff",Vector3(-.2,0,0))
			"auriculares":
				for s in [-1,1]:m.bola(s*.48,.18,-.02,.16,.28,.26,"ff6f9a")
				for i in 9:
					var a=PI*i/8.
					m.bola(cos(a)*.48,.24+sin(a)*.44,-.04,.11,.11,.1,"4a3f6a")
			"bigote":for s in [-1,1]:m.bola(s*.08,.065,.39,.18,.07,.07,hair,Vector3(0,0,s*.25))
	m.poner(head)
	# Ojos aparte, para que parpadeen.
	var eyes=Node3D.new()
	head.add_child(eyes)
	eyes.position=Vector3(0,.2,0)
	m=Molde.new()
	for s in [-1,1]:
		m.bola(s*.17,0,.325,.19,.24,.08,"ffffff",Vector3(0,s*.35,0))
		m.bola(s*.165,-.01,.352,.145,.19,.06,["5b3a22","3f6f4a","3a5f8f"][absi(hash(k))%3],Vector3(0,s*.35,0))
		m.bola(s*.165,-.015,.369,.085,.12,.04,"251a28",Vector3(0,s*.35,0))
		m.bola(s*.165+.03,.035,.383,.042,.05,.02,"ffffff")
		m.bola(s*.165-.025,-.045,.383,.022,.026,.02,"ffffff")
		m.tira([Vector3(s*.08,.075,.375),Vector3(s*.16,.115,.365),Vector3(s*.25,.085,.33),Vector3(s*.285,.1,.3)],.009,.012,"3a2028")
	m.poner(eyes)
	if "anteojos" in extra:
		m=Molde.new()
		for s in [-1,1]:
			for i in 14:
				var a=i*TAU/14.
				m.caja(s*.18+.135*cos(a),.2+.135*sin(a),.395,.034,.064,.03,"6a3f8c",Vector3(0,0,a))
		m.caja(0,.21,.4,.1,.03,.03,"6a3f8c")
		m.poner(head)
	var limbs=[]
	for s in [-1,1]:
		var arm=Node3D.new()
		parent.add_child(arm)
		arm.position=Vector3(s*.31,1.04,0)
		m=Molde.new()
		var sleeve=two if wear in ["jardinero"] else one
		m.bola(0,-.09,0,.23,.27,.23,sleeve)
		if wear in ["buzo","camisa"]:m.bola(s*.015,-.24,0,.19,.28,.19,sleeve)
		else:m.bola(s*.015,-.24,0,.155,.28,.155,skin)
		m.bola(s*.02,-.41,.01,.18,.18,.18,skin)
		m.bola(-s*.05,-.4,.06,.08,.1,.08,skin)
		m.poner(arm)
		var leg=Node3D.new()
		parent.add_child(leg)
		leg.position=Vector3(s*.15,.61,0)
		m=Molde.new()
		var pants=one if wear=="jardinero" else (two if wear in ["remera","camisa"] else ["5a6fa8","6a5f8c","4f7f8f"][absi(hash(k))%3])
		if wear=="vestido":m.bola(0,-.2,0,.17,.42,.17,skin)
		else:m.bola(0,-.18,0,.27,.5,.27,pants)
		m.bola(0,-.38,0,.18,.14,.18,"ffffff")
		m.bola(0,-.49,.05,.25,.18,.4,["ff7f96","fff6de","ffd257","8f6fd8"][absi(hash(k))%4])
		m.caja(0,-.555,.05,.22,.05,.36,"ffffff")
		m.poner(leg)
		limbs.append([arm,leg])
	parent.scale=Vector3.ONE*r[6]
	return {"arms":limbs,"look":{"skin":skin,"hair":hair,"color":one if wear!="delantal" else two,"bun":style in ["rodete"],"peinado":style,"extras":extra,"segundo":two,"cabeza":head,"ojos":eyes,"cuerpo":body,"talla":r[6]}}

# Vida mínima de cualquier persona cercana: parpadea, respira y mueve la cabeza.
static func vivir(look,t,talking=false,side=0.):
	var head=look.cabeza
	var shift=t+look.talla*17.+head.get_instance_id()%7
	look.ojos.scale.y=.1 if fmod(shift,3.7)<.11 else 1.
	look.cuerpo.scale=Vector3.ONE*(1.+.012*sin(shift*2.4))
	if talking:
		head.rotation=Vector3(.07*sin(shift*5.),side+.08*sin(shift*1.9),.08*sin(shift*3.1))
	else:
		head.rotation=Vector3(.03*sin(shift*1.1),.28*sin(shift*.43)*absf(sin(shift*.17)),.03*sin(shift*.9))
