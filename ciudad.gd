extends Node3D
const SECTORES={
 "Verdulería":["Pera","Banana","Frutilla","Tomate","Manzana","Naranja"],
 "Lácteos":["Leche","Yogur","Queso","Manteca","Carne"],
 "Kiosco":["Caramelo","Chocolate","Galleta","Alfajor"],
 "Panadería":["Pan","Harina","Medialuna","Huevo"],
 "Higiene":["Champú","Jabón","Cepillo","Toalla"],
 "Limpieza":["Detergente","Esponja","Escoba","Paño"],
 "Ropa nueva":["Vestido","Short","Buzo","Moño"],
 "Despensa":["Agua","Sal","Levadura","Aceite"],
 "Electro":["Licuadora","Tostadora","Cafetera","Radio"]}
const Figura=preload("res://figura.gd")
const Viviendas=preload("res://viviendas.gd")
const Gondolas=preload("res://gondolas.gd")
const Importada=preload("res://importada.gd")
const CALLE=10.6
# Calzadas y sendas peatonales (x, z, ancho, largo): el dibujo, los caminos y las bicis usan estas mismas listas.
const CALZADAS=[Rect2(7.8,19.,5.6,78.),Rect2(-20.8,69.,5.6,28.),Rect2(-62.4,70.2,92.,3.6),Rect2(-62.4,87.2,92.,3.6)]
const SENDAS=[Rect2(7.8,19.4,5.6,2.3),Rect2(7.8,33.95,5.6,2.3),Rect2(7.8,50.8,5.6,2.3),Rect2(7.8,70.4,5.6,3.2),Rect2(-20.8,70.4,5.6,3.2),Rect2(7.8,87.4,5.6,3.2),Rect2(-20.8,87.4,5.6,3.2),Rect2(5.3,70.2,2.2,3.6),Rect2(5.3,87.2,2.2,3.6),Rect2(-14.9,70.2,2.2,3.6),Rect2(-14.9,87.2,2.2,3.6),Rect2(-33.7,70.2,2.2,3.6),Rect2(-33.7,87.2,2.2,3.6),Rect2(14.6,70.2,2.2,3.6),Rect2(14.6,87.2,2.2,3.6)]
const TONOS=["ff8786","78cfc4","ffc862","bba1e6","8bc987","8ebfee","ffaabb","f09c66"]
const DEST={"Jacarandás":Vector3(0,0,72),"Rosales":Vector3(0,0,89),"Casa":Vector3(9.6,0,4.4),"Plaza":Vector3(-5,0,26),"Súper":Vector3(-8,0,41),"Heladería":Vector3(22,0,25),"Veterinaria":Vector3(22,0,35),"Café":Vector3(22,0,48),"Calle":Vector3(9.6,0,14.5)}
var g
var h
var w
var walls=[]
var people=[]
var sections={}
var greens=[]
var copas=[]
var wheels=[]
var bikes=[]
var checkout
var cart
var bag
var umbrella
var kitten
var trees=[]
var lastseason=-1
var order
var pond
var fronts=[]
var splash=[]
var racks=[]
var carts=[]
var buildings=[]
var locales=[]
func b(n,x,y,z,a,d,f,c):return h.box(n,x,y,z,a,d,f,c)
func e(n,x,y,z,a,d,f,c):return h.pod(n,x,y,z,a,d,f,c)
func node(n,x,y,z):return w.group(n,x,y,z)
func prop(k,x,z,a=0.,d=0.):
	return h.group(k,Vector3(x,0,z),a,d)
func signboard(n,label,x,y,z,width,col="fff1cd",angle=0.):
	var q=node(n,x,y,z)
	q.rotation.y=angle
	b(q,0,0,0,width,.65,.12,"855664")
	b(q,0,0,.071,width-.08,.55,.06,col)
	w.sign_at(q,label,0,0,.114,minf(.0065,width/(label.length()*46.)))
	return q
# "modelo" es un comercio o el número de una de las cinco casas oficiales: el frente y el techo salen de viviendas.gd.
func house(title,x,z,a,d,col,west,modelo=null):
	var shop=modelo is String
	var ficha=null
	if modelo!=null:
		ficha=Viviendas.NEGOCIO[modelo] if shop else Viviendas.FICHA[modelo]
		col=ficha.muro
	var front_width=d if west else a
	var base=node(self,x,0,z)
	for j in int(d):
		b(base,0,-.012,j-d/2.+.5,a,.06,.994,(["dfe3ee","eceef6"] if shop and modelo=="Súper" else ["ffe3c3","ffecd5"])[j%2])
	var roof=node(base,0,0,0)
	roof.set_meta("oclusion","unidad")
	if modelo!=null:
		var crown=node(roof,-a*.5 if west else 0.,0,0. if west else -d*.5)
		crown.rotation.y=-PI/2. if west else PI
		if shop:Viviendas.cumbre(modelo,crown,front_width,a if west else d)
		else:Viviendas.arriba(modelo,crown,front_width,d)
	if modelo==null or (shop and modelo in ["Súper","Heladería"]):
		b(roof,0,4.24,0,a+.1,.3,d+.1,Color(ficha.teja).to_html(false) if shop else col)
		b(roof,0,4,0,a+.06,.16,d+.06,"fff2d5")
	buildings.append([base,roof,a,d])
	locales.append({"nombre":title,"tipo":modelo if shop else "casa","base":base,"techo":roof,"ancho":a,"hondo":d})
	for j in 4:
		var side=j%2==1
		var gate=j==(1 if west else 0)
		var length=d if side else a
		var wall=node(base,0 if not side else (-a/2. if j==1 else a/2.),0,0 if side else (-d/2. if j==0 else d/2.))
		wall.rotation.y=[PI,-PI/2.,0.,PI/2.][j]
		walls.append([wall,side,length])
		if gate and modelo!=null:
			var bumps=Viviendas.negocio(modelo,wall,front_width) if shop else Viviendas.abajo(modelo,wall,front_width)
			for s in [-1,1]:
				var mid=wall.to_global(Vector3(s*(front_width+3.)*.25,0,0))
				var span=(front_width-3.)*.5
				w.solid(mid.x,mid.z,.2 if side else span,span if side else .2)
				var door=node(wall,s*.74,0,0)
				fronts.append([door,s,wall])
				Viviendas.puerta(ficha,door,s,not shop,Viviendas.llano(modelo) if shop else "casa_%d"%modelo)
			for c in bumps:
				var p=wall.to_global(Vector3(c[0],0,c[1]))
				w.solid(p.x,p.z,c[3] if side else c[2],c[2] if side else c[3])
			locales.back().frente=wall
			locales.back().vano=1.5
			rotulo(title,modelo,wall,roof)
			continue
		if modelo!=null:
			# Medianeras con ventanas que dejan ver de los dos lados. El fondo de un comercio lleva estanterías.
			var blind=shop and j==(3 if west else 2)
			Viviendas.medianera(ficha,wall,Viviendas.llano(modelo) if shop else "casa_%d"%modelo,length,[] if blind else Viviendas.centros(length) if shop else [-length*.26,length*.26])
			var p=wall.to_global(Vector3.ZERO)
			w.solid(p.x,p.z,.2 if side else length,length if side else .2)
			continue
		var span=(length-3.)/2. if gate else length
		for s in ([-1,1] if gate else [0]):
			var dx=s*(1.5+span*.5)
			b(wall,dx,.56,0,span,1.08,.17,col)
			b(wall,dx,3.43,0,span,1.08,.17,col)
			b(wall,dx,1.13,0,span,.12,.3,"ffefd9")
			for i in range(0,int(span)+1,2):b(wall,dx-span*.5+i,2,0,.14,1.93,.17,"fff2de")
			var p=wall.to_global(Vector3(dx,0,0))
			w.solid(p.x,p.z,.2 if side else span,span if side else .2)
		if gate:
			for i in 14:
				var aw=b(wall,(i-6.5)*.45,3.04,.66,.45,.14,1.37,[col,"fff6d8"][i%2])
				aw.rotation.x=.18
				e(wall,(i-6.5)*.45,2.89,1.31,.46,.32,.2,[col,"fff6d8"][i%2])
			signboard(wall,title,0,3.64,.14,5)
			for s in [-1,1]:
				b(wall,s*1.57,1.52,0,.22,3.04,.33,"fff5d9")
				var door=node(wall,s*.74,0,0)
				fronts.append([door,s,wall])
				b(door,0,1.4,0,1.47,2.78,.14,col)
				b(door,0,1.84,.085,1.25,1.52,.07,"a4e0de")
				b(door,-s*.55,1.25,.18,.08,.42,.09,"fef3c6")
	var back=node(base,0,0,d*.5-.18)
	signboard(back,title,0,3.41,0,5,"fff5cb",PI)
	walls.append([back,false,a])
	for i in range(-int(a/2)+2,int(a/2),4):
		b(roof,i,3.8,0,2.6,.12,.58,"fffbe5")
# Casa modelada afuera, con su lote completo. "x,z" es el centro del cuerpo y el frente mira a la calle.
func importada(title,x,z,modelo):
	var a=Importada.ancho(modelo)
	var d=Importada.hondo(modelo)
	var hole=Importada.vano(modelo)
	var base=node(self,x,0,z)
	base.rotation.y=PI
	for j in int(ceil(d)):b(base,0,.022,(j+.5)*d/ceil(d)-d*.5,a-.1,.06,d/ceil(d)-.006,["ffe3c3","ffecd5"][j%2])
	var part=func(k,unit=true):
		var n=node(base,0,0,0)
		if unit:n.set_meta("oclusion","unidad")
		Importada.pieza(modelo,k,n)
		return n
	part.call("suelo",false)
	var roof=part.call("techo")
	buildings.append([base,roof,a,d])
	for k in ["frente","izquierda","derecha","fondo","cerco_i","cerco_d","cerco_f","jardin_i","jardin_d","jardin_li","jardin_ld","jardin_f","cerezo","arce","buzon"]:part.call(k)
	# El banco de la vereda se usa.
	var seat=Importada.CASAS[modelo].banco
	var bench=prop("Banco de "+title,x-seat[0],z-seat[1],seat[2],seat[3])
	bench.set_meta("oclusion","unidad")
	var turned=node(bench,seat[0],0,seat[1])
	turned.rotation.y=PI
	Importada.pieza(modelo,"banco",turned)
	sections["Banco de "+title]=Vector3(x-seat[0],0,z-seat[1]-.75)
	var gate=node(base,hole[0],0,d*.5)
	var door=node(gate,-hole[1]*.5+.08,0,-.02)
	Importada.pieza(modelo,"hoja",door)
	fronts.append([door,1,gate,1.75])
	locales.append({"nombre":title,"tipo":"casa","base":base,"techo":roof,"ancho":a,"hondo":d,"frente":gate,"vano":hole[1]*.5})
	# Lo que no se atraviesa, en medidas de la casa: centro y tamaño.
	var left=hole[0]-hole[1]*.5+a*.5
	var right=a*.5-hole[0]-hole[1]*.5
	for r in [[-a*.5+left*.5,d*.5-.08,left,.2],[a*.5-right*.5,d*.5-.08,right,.2],[-a*.5+.08,0,.2,d],[a*.5-.08,0,.2,d],[0,-d*.5+.08,a,.2]]+Importada.CASAS[modelo].choques:
		w.solid(x-r[0],z-r[1],r[2],r[3])
	return base
func rotulo(title,modelo,wall,roof):
	var letters
	match modelo:
		"Café":letters=w.sign_at(roof.get_child(0),"Café",0,4.42,.42,.0098)
		"Veterinaria":letters=w.sign_at(roof.get_child(0),"Huellitas",0,4.35,.46,.0092)
		"Heladería":letters=w.sign_at(wall,"Heladería",0,4.7,.48,.0098)
		"Súper":letters=w.sign_at(wall,"SÚPER",0,5.1,.48,.0135)
		_:
			var z=[1.36,1.36,1.7,1.98,1.52][modelo]
			var y=[3.0,3.0,3.1,2.86,3.05][modelo]
			b(wall,0,y,z,1.5,.42,.07,Viviendas.FICHA[modelo].puerta)
			b(wall,0,y,z+.03,1.4,.32,.05,"fff6e6")
			letters=w.sign_at(wall,title,0,y,z+.065,.0042)
	if modelo is String:
		letters.modulate=Color("fff6e0" if modelo!="Veterinaria" else "6a3fae")
		letters.outline_modulate=Color({"Café":"5a3424","Heladería":"b83a80","Súper":"8a4420","Veterinaria":"ffffff"}[modelo])
		letters.outline_size=14
func person(k,x,z,_c,path=[],angle=PI):
	var a=prop(k,x,z)
	a.rotation.y=angle
	# El aspecto depende del nombre, no del orden en que se crea cada persona.
	var made=Figura.armar(a,k)
	people.append([a,path,0,made.arms,k,made.look])
func fruit(n,k,x,y,z,s=1.):
	var q=node(n,x,y,z)
	q.scale=Vector3.ONE*s
	var c=color(k)
	match k:
		"Carne":e(q,0,.075,0,.45,.15,.43,"c75049")
		"Hamburguesa":
			for i in 5:e(q,0,.04+.063*i,0,.47,.11,.44,["e69d56","783b33","ffcd45","e64a39","ffba57"][i])
		"Pizza de Mora":
			e(q,0,.06,0,.52,.11,.52,"db8d44")
			e(q,0,.105,0,.46,.06,.46,"ffdd75")
			for i in 4:e(q,.13*cos(i*1.57),.14,.13*sin(i*1.57),.095,.029,.095,"e05943")
		"Ensalada","Licuado","Fideos","Panqueques":
			e(q,0,.085,0,.44,.16,.44,"ffc766")
			for i in 4:e(q,.12*cos(i*1.57),.16,.12*sin(i*1.57),.13,.1,.13,TONOS[i])
		"Frutilla":
			for i in 3:e(q,0,.25-.075*i,0,.3-.07*i,.2,.29-.07*i,c)
			for i in 6:e(q,.13*cos(i*1.05),.2-.05*(i%2),.13*sin(i*1.05),.025,.035,.025,"ffe08a")
			for i in 5:e(q,.075*cos(i*1.26),.345,.075*sin(i*1.26),.13,.04,.07,"589748").rotation.y=-i*1.26
		"Pera","Tomate","Manzana","Naranja":
			e(q,0,.14,0,.33,.32,.31,c)
			if k=="Pera":e(q,0,.26,0,.22,.29,.22,c)
			b(q,0,.35,0,.038,.17,.034,"75452e").rotation.z=-.2
			e(q,.075,.39,0,.2,.054,.09,"589748").rotation.z=.33
		"Banana","Medialuna","Pan":
			for i in 5:e(q,(i-2)*.089,.099+pow(i-2,2)*.019,0,.19,.16,.23,c)
		"Agua","Aceite","Leche","Champú","Detergente","Yogur":
			b(q,0,.2,0,.26,.4,.26,c)
			b(q,0,.2,0,.28,.15,.28,"fff3d6")
			b(q,0,.44,0,.15,.08,.14,"4c93ac")
		"Caramelo":
			e(q,0,.13,0,.26,.26,.23,c)
			for j in [-1,1]:b(q,.17*j,.14,0,.11,.13,.13,"f7c84f").rotation.z=.6
		"Huevo","Galleta","Alfajor":e(q,0,.18,0,.32,.34,.27,c)
		"Vestido","Short","Buzo","Moño":
			b(q,0,.22,0,.35,.39,.11,c)
			for j in [-1,1]:b(q,.205*j,.35,0,.145,.17,.11,c).rotation.z=.46*j
			if k=="Vestido":e(q,0,.07,0,.55,.26,.19,c)
		"Licuadora","Tostadora","Cafetera","Radio":
			b(q,0,.13,0,.42,.25,.25,c)
			b(q,0,.34,0,.29,.19,.19,"bbe7e1")
			for j in [-1,1]:e(q,j*.11,.12,-.14,.07,.07,.05,"fff8e3")
		"Helado":
			e(q,0,.11,0,.36,.27,.36,"f6b578")
			for i in 3:e(q,(i-1)*.12,.26+i%2*.08,0,.21,.21,.23,["8e5039","fff6dc","ef9dac"][i])
		_:
			b(q,0,.15,0,.32,.3,.18,c)
			b(q,0,.14,0,.33,.068,.19,"ffe7a5")
	return q
func color(k):
	if k=="Manzana":return "e64948"
	if k=="Naranja":return "ff9828"
	var keys=["Pera","Banana","Frutilla","Tomate","Leche","Yogur","Queso","Manteca","Caramelo","Chocolate","Galleta","Alfajor","Pan","Harina","Medialuna","Huevo"]
	var i=keys.find(k)
	if i>=0:return ["add53c","ffcd36","ef385a","fa5131","b4daef","ea7daf","ffbd52","ffdc84","f96793","834834","c58350","c26f47","d08c4f","ffe5bb","e49342","fff2d8"][i]
	return TONOS[absi(k.hash())%8]
func market():
	house("Mercado Arcoíris",-8,52,26.,30.,"62b7af",false,"Súper")
	for i in SECTORES.size():
		var key=SECTORES.keys()[i]
		var x=-16.+(i%4)*6. if i<8 else -8.
		var z=46.+floori(i/4.)*10. if i<8 else 63.
		var n=prop(key,x,z,2.55,1.26)
		sections[key]=Vector3(x,.055,z-1.45)
		racks.append(n)
		n.set_meta("oclusion","unidad")
		var turned=node(n,0,0,0)
		turned.rotation.y=PI
		Gondolas.pieza(turned,key)
		var high=2.42 if key in ["Verdulería","Lácteos"] else 2.3
		w.sign_at(turned,key,0,high,.21,.0062)
	var q=prop("Caja",1,39.6,3.8,1.2)
	b(q,0,.48,0,3.82,1,1.2,"58bdb1")
	b(q,0,1.03,0,3.87,.12,1.26,"494158")
	b(q,0,1.09,0,.31,.05,1.21,"fc586b")
	b(q,-1.23,1.4,0,.69,.58,.31,"70556e")
	signboard(q,"Caja",-1.5,1.56,-.19,.97,"fff4d9",PI)
	for j in 3:
		for i in 3:b(q,.96+i*.105,1.12,-.44+j*.1,.085,.045,.08,"fff4cd")
	b(q,1.07,1.21,-.07,.39,.18,.08,"80edbd")
	sections.Caja=Vector3(1,0,38.3)
	checkout=node(q,0,1.12,0)
	person("Vera",1,40.63,"69bda7")
	for i in 2:
		var x=[-3.7,-15.8][i]
		var k="Caja "+str(i+2)
		q=prop(k,x,39.6,3.4,1.2)
		b(q,0,.48,0,3.42,1,1.2,["8ebfee","ffaabb"][i])
		b(q,0,1.03,0,3.47,.12,1.26,"494158")
		b(q,0,1.09,0,.31,.05,1.21,"fc586b")
		b(q,-1.13,1.4,0,.69,.58,.31,"70556e")
		b(q,1.07,1.21,-.07,.39,.18,.08,"80edbd")
		signboard(q,k,-1.2,1.56,-.19,.97,"fff4d9",PI)
		sections[k]=Vector3(x,0,38.3)
		person(["Otto","Mía"][i],x,40.63,["8ebfee","ffaabb"][i])
	person("Tito",-4.8,50,"f2a65a")
	var rack=prop("Carritos",-11.46,39.4,1.7,1.)
	for j in 2:shopping(node(rack,j-.5,0,0))
	cart=node(g.mora,0,0,1.)
	shopping(cart)
	cart.hide()
	bag=node(g.mora,.49,.26,.12)
	b(bag,0,.24,0,.39,.49,.36,"f0c591")
	e(bag,0,.53,0,.29,.23,.06,"a16048")
	bag.hide()
	person("Nina",22,14,"db82a8")
func shopping(q):
	for s in [-1,1]:
		b(q,.36*s,.62,0,.05,.42,.72,"8bb8c5")
		b(q,.36*s,.73,-.39,.05,.56,.05,"7996ae")
		for a in [-1,1]:e(q,.29*s,.17,a*.27,.13,.23,.23,"513955")
	b(q,0,.99,-.4,.82,.09,.09,"ed697d")
	b(q,0,.4,0,.76,.09,.72,"80aebe")
	for i in 6:b(q,i*.13-.32,.61,.37,.054,.46,.05,"95cfda")
	b(q,0,.84,.36,.77,.07,.07,"6399b5")
func cafe(k,z,c,name):
	house(k,23,z,11.,9.,c,true,k)
	for j in [-1,1]:
		var out=prop(k+" afuera "+str(j),15.2,z+2.9*j,.9,.9)
		out.rotation.y=-PI/2.
		Viviendas.terraza(k,out)
	interior(k,z,c)
	var n=prop(k,25,z,1.46,5.)
	b(n,0,.51,0,1.48,1.02,5,c)
	b(n,0,1.04,0,1.62,.11,5.16,"fff8d2")
	for j in 5:
		if k=="Heladería":
			b(n,0,1.11,j-2,1.22,.13,.87,"bbc9cf")
			for s in [-1,1]:e(n,s*.25,1.22,j-2,.58,.37,.81,["ff8ba8","995a39","fff1dc","c39363","b0d26e"][j])
		else:fruit(n,["Pan","Medialuna","Leche","Galleta","Cafetera"][j] if k=="Café" else ["Champú","Toalla","Jabón","Cepillo","Leche"][j],0,1.12,j-2,1.42)
	sections[k]=Vector3(23.4,0,z)
	person(name,26.35,z,c,[],-PI/2)
	for j in [-1,1]:
		var seat=prop(k+str(j),20.55,z+2.63*j,1.53,1.33)
		e(seat,0,.4,0,.57,.84,.57,"cc8866")
		e(seat,0,.86,0,1.61,.15,1.42,"fff0d7")
		if k=="Veterinaria":
			e(seat,0,.98,0,1.27,.18,1.19,"8bd4c9")
			fruit(seat,"Champú",.41,1.,0)
		elif k=="Café":
			e(seat,0,.97,0,.75,.08,.61,"8ab5cb")
			fruit(seat,"Medialuna",0,1.,0)
		else:fruit(seat,"Helado",0,.94,0,1.23)
		for side in [-1,1]:
			e(seat,side*1.11,.34,0,.68,.67,.68,c)
			e(seat,side*1.11,.58,0,.73,.21,.73,"ffefc7")
func animal(n,c):
	e(n,0,.33,0,.56,.58,.64,c)
	e(n,0,.64,.23,.68,.59,.57,c)
	for j in [-1,1]:
		e(n,.31*j,.74,.17,.25,.47,.29,"8c5a47")
		e(n,.13*j,.68,.49,.069,.089,.04,"372b44")
		e(n,.15*j,.109,.23,.18,.19,.23,"fff3d6")
	e(n,0,.56,.5,.16,.107,.11,"52304c")
func park():
	for x in [-29.,-23.,-17.,-11.,-7.,-2.,2.]:
		for z in [22.4,31.6]:
			var n=node(self,x,0,z)
			trees.append(n)
			w.solid(x,z,.53,.53)
			var leaf=Viviendas.plantar(n,1)
			leaf.rotation.y=x+z
			copas.append([leaf,[0,1,2,3] if int(absf(x))%2 else [0,1,1,3]])
	for x in [-27.,-18.,-10.,.5]:
		var bench=prop("Banco"+str(x),x,27,2.51,.85)
		for j in 3:b(bench,0,.64+j*.19,.31,2.5,.13,.1,"e29c68")
		b(bench,0,.55,0,2.52,.12,.83,"c38158")
		for j in [-1,1]:b(bench,j,.25,0,.16,.52,.63,"70455d")
	person("Sol",-9,24,"f5ae44",[Vector3(-9,0,24),Vector3(1,0,24),Vector3(-9,0,24)])
	person("Leo",3,32,"70b7da",[Vector3(3,0,32),Vector3(3,0,26),Vector3(3,0,32)])
func transport():
	for type in 2:
		var v=node(g.mora,0,0,0)
		bikes.append(v)
		v.hide()
		if type:
			b(v,0,.38,0,1.57,.48,2.54,"fd877b")
			b(v,0,.68,.87,1.48,.17,.74,"ffd09c")
			b(v,0,.68,-.92,1.45,.31,.6,"ffb080")
			for s in [-1,1]:
				b(v,.74*s,.72,0,.12,.39,1.46,"ea5969")
				e(v,s*.47,.46,1.27,.37,.21,.11,"fff7ad")
		else:
			for s in [-1,1]:b(v,0,.51,s*.34,.09,.91,.08,"f58ead").rotation.x=.87*s
			b(v,0,.81,.54,.06,.72,.07,"7e7291")
			b(v,0,1.15,.54,.72,.067,.082,"f47e97")
		for s in [-1,1]:
			for j in ([-1,1] if type else [0]):
				var n=node(v,.76*j,.32,s*(.8 if type else .62))
				wheels.append(n)
				e(n,0,0,0,.21,.64,.64,"403552")
				e(n,0,0,0,.23,.49,.49,"ffe6be")
				b(n,0,0,0,.24,.43,.065,"8dacbc")
	umbrella=node(g.mora,.39,1.,.23)
	b(umbrella,0,.67,0,.042,1.46,.042,"755776")
	for i in 8:
		var a=i*PI/4
		e(umbrella,-.19+.42*sin(a),1.11,.42*cos(a),1.09,.38,1.09,["ff7c96","ffe08e"][i%2])
	e(umbrella,-.19,1.32,0,.99,.32,.99,"ff9ca3")
	umbrella.hide()
func build(game):
	g=game
	h=g.home
	w=g.world
	b(self,-14,-.046,43,100,.04,60,"92c887")
	b(self,CALLE,-.017,44,5.6,.051,50,"9795aa")
	# Veredas anchas: la del oeste para caminar, la de los comercios también para sentarse.
	for path_now in [[5.,7.8],[13.4,17.6]]:
		var wide=path_now[1]-path_now[0]
		b(self,path_now[0]+wide*.5,.005,44,wide,.051,50,"e8d9c3")
		for j in 25:b(self,path_now[0]+wide*.5,.032,20+j*2,wide,.004,.05,"d5c3a8")
		b(self,7.72 if path_now[0]<8. else 13.48,.03,44,.16,.08,50,"c9bba6")
	for s in [-1,1]:
		w.solid(9.6+s*12.4,13.4,21.6,.13)
	w.solid(27.,14.2,6.1,.12)
	for j in 24:b(self,CALLE,.024,21+j*2,.13,.023,.86,"fff4ce")
	for z in [20.55,35.1]:
		b(self,-20,.021,z,80,.034,2.57,"e9cead")
		for j in 8:b(self,CALLE-2.35+j*.68,.046,z,.4,.023,2.22,"fff6d7")
	for i in 8:b(self,9.6,.03,15.25+i*.6,2.55,.035,.3,"fff4de")
	for q in SENDAS:
		# Las de las esquinas y las dos primeras ya están pintadas.
		if q.position.y==50.8:
			for j in 8:b(self,CALLE-2.35+j*.68,.046,q.get_center().y,.4,.023,2.22,"fff6d7")
		elif q.size.x<3.:
			for j in 5:b(self,q.get_center().x,.045,q.position.y+.36+j*.72,2.,.016,.38,"fff8dc")
	market()
	cafe("Heladería",25,"f38da9","Lola")
	cafe("Veterinaria",35,"7dc2ae","Ada")
	cafe("Café",48,"d19c7e","Bruno")
	park()
	transport()
	kitten=prop("Coco",21,35)
	preload("res://parque.gd").gatito(kitten)
	kitten.scale=Vector3.ONE*1.15
	pool()
	for i in 10:splash.append(e(self,0,0,0,.16,.11,.17,"d5f8ff"))
	for n in w.close_trees:
		for m in n.get_children():
			if m is MeshInstance3D and m.scale.x>2:greens.append(m)
	for x in [-64,34]:
		for j in 13:
			e(self,x,1.12,16+j*3.31,3.7,4.1+sin(j),4.1,"68a285")
	residential()
	for a in [g.mora,g.luma]:a.rebuild()
func season(i):
	if lastseason==i:return
	lastseason=i
	# Cada árbol cambia de copa con la estación.
	for r in copas:r[0].mesh=Viviendas.copa(r[1][i])
	for j in greens.size():
		var n=greens[j]
		n.material_override=h.paint([["feb6cb","f384a8","90cd77"],["68b076","92c962","4c9873"],["e79742","c96039","ffbf57"],["d7eff7","f5f5ff","91bbbd"]][i][j%3])
		n.visible=i!=3 or j%2==0
	for n in w.flowers:n.visible=i<2
func tick(dt,l):
	if g.vecinos:g.vecinos.tick(dt)
	if g.gente:g.gente.tick(dt)
	var t=g.time
	var p=g.mora.position
	season(l.state.season)
	w.water.material_override.set_shader_parameter("reloj",t)
	for r in people:
		var a=r[0]
		if r[1].size():
			var d=r[1][r[2]]
			if a.position.distance_to(d)<.05:r[2]=(r[2]+1)%r[1].size()
			else:
				r[2]=g.gente.paso(a,r[1],r[2],dt,1.18)%r[1].size()
				g.gente.caminar(r[3],t*7.)
		if a.visible and a.position.distance_squared_to(p)<500.:
			var talk=g.gente.todos.has(r[4]) and g.gente.conversa(g.gente.todos[r[4]])
			Figura.vivir(r[5],t,talk)
		if not r[4] in g.gente.PERSONAS:r[3][0][0].rotation.x=-1.4+.36*sin(t*12) if r[4]=="Vera" and l.scanning else .12*sin(t*2)
	for pair in fronts:
		var opened=p.distance_to(pair[2].global_position)<3.2
		# Las puertas se abren para cualquiera que se acerque.
		if not opened:
			for r in people:
				if r[0].visible and r[0].position.distance_squared_to(pair[2].global_position)<4.6:opened=true;break
		# Hoja de bisagra o doble hoja corrediza.
		if pair.size()>3:pair[0].rotation.y=move_toward(pair[0].rotation.y,pair[3] if opened else 0.,dt*4.)
		else:pair[0].position.x=move_toward(pair[0].position.x,(2.27 if opened else .74)*pair[1],dt*5)
	var outside=p.z>3.3 and not indoors(p)
	umbrella.visible=l.state.umbrella and outside
	for q in bikes:q.hide()
	if l.travel and outside and p.z>13.5:
		bikes[l.travel-1].show()
		g.mora.body.position.y+=.215-g.mora.Modelo.ALTO
		for i in 2:
			g.mora.limbs[i].rotation.x=-1.19
			g.mora.limbs[2+i].rotation.x=-1.18+(.36*sin(t*8+i*PI) if l.travel==1 else 0.)
	cart.position=Vector3(1.28,0,0) if p.distance_to(sections.Caja)<.85 else Vector3(0,0,1.)
	cart.visible=l.state.cart and p.z>36 and p.z<68 and p.x<5.6
	bag.visible=l.state.bag.size()>0 and not cart.visible and g.held=="" and not w.swimming
	kitten.visible=l.state.pet or p.distance_to(Vector3(21,0,35))<17
	if l.state.pet:
		var delta=g.luma.position+Vector3(.64,0,.25)-kitten.position
		if delta.length()>.61:
			kitten.position=kitten.position.move_toward(g.luma.position+Vector3(.64,0,.25),dt*3.5)
			kitten.rotation.y=atan2(delta.x,delta.z)
	if w.swimming:
		g.mora.body.rotation.x=1.03
		for j in 2:g.mora.limbs[j+2].rotation.x=.68*sin(t*8+j*PI)
	for j in splash.size():
		var n=splash[j]
		n.visible=w.swimming
		if w.swimming:
			var u=fmod(t*1.55+j*.31,1.)
			n.position=Vector3(p.x+cos(j*4.)*(.32+u),.19+u*(1.-u)*1.78,p.z+sin(j*4.)*(.32+u))
			n.scale=Vector3.ONE*(.13-.11*u)
func en_calle(p):
	for q in CALZADAS:
		if q.has_point(Vector2(p.x,p.z)):return true
	return false
func en_senda(p):
	for q in SENDAS:
		if q.has_point(Vector2(p.x,p.z)):return true
	return false
func indoors(p):
	for r in buildings:
		if abs(p.x-r[0].position.x)<r[2]*.5 and abs(p.z-r[0].position.z)<r[3]*.5:return true
	return p.z<3.2
func interior(k,z,col):
	var back=node(self,27.98,0,z)
	back.rotation.y=-PI/2.
	b(back,0,1.74,0,8.75,3.51,.19,col)
	signboard(back,{"Heladería":"Dulce Nube","Café":"Café Canela","Veterinaria":"Huellitas"}[k],0,2.65,.15,3.92)
	for s in [-1,1]:
		var x=s*2.96
		b(back,x,1.45,.15,1.8,2.65,.25,"fff1d5")
		for j in 3:
			b(back,x,.52+j*.79,.31,1.8,.11,.55,"97654b")
			for l in 3:
				var dx=x+(l-1)*.54
				var y=.58+j*.79
				if k=="Heladería":
					e(back,dx,y+.19,.33,.44,.43,.43,TONOS[(j+l)%8])
					e(back,dx-.06,y+.36,.32,.22,.18,.22,"fff1e5")
					e(back,dx,y+.47,.32,.11,.11,.11,"e03053")
				elif k=="Café":
					e(back,dx,y+.21,.3,.43,.42,.42,["cd7950","a8613d","76483c"][j])
					b(back,dx,y+.41,.3,.32,.1,.32,"66404c")
					b(back,dx,y+.2,.52,.19,.14,.03,"fff0bb")
				else:fruit(back,["Champú","Detergente","Yogur"][j],dx,y,.34)
		var light=node(self,24.8,0,z+s*2.4)
		b(light,0,3.16,0,.04,1.2,.04,"75495b")
		e(light,0,2.56,0,.82,.49,.82,col)
		e(light,0,2.41,0,.52,.33,.52,"ffefaa")
	if k=="Veterinaria":
		for i in 2:b(back,0,1.76,.21,.32 if i else 1.14,1.14 if i else .32,.14,"e75273")
	elif k=="Heladería":
		for i in 13:e(back,(i-6)*.31,2.15,.14,.29,.32,.29,TONOS[i%8])
	else:
		b(back,0,1.38,.32,2.12,1.32,.66,"514655")
		for s in [-1,1]:
			b(back,.52*s,1.72,.69,.6,.24,.1,"b2eae3")
			e(back,.52*s,1.11,.74,.32,.33,.33,"fff3ca")
	walls.append([back,true,9.])
func pool():
	var mat=ShaderMaterial.new()
	mat.shader=Shader.new()
	mat.shader.code="""shader_type spatial;
	uniform float reloj;
	uniform vec2 centro;
	uniform float fuerza;
	void fragment(){
		vec2 p = (INV_VIEW_MATRIX*vec4(VERTEX,1.0)).xz;
		float a = sin(p.x*5.0+reloj*1.8+sin(p.y*5.0))+cos(p.y*7.0-reloj+p.x*2.0);
		ALBEDO=mix(vec3(0.035,0.47,0.67),vec3(0.35,0.91,0.94),0.46+a*0.21);
		ALBEDO+=vec3(0.27)*smoothstep(1.72,1.97,a);
		float r=distance(p,centro);
		float ripple=sin(r*17.-reloj*6.)*exp(-r*1.7)*fuerza;
		NORMAL=normalize(NORMAL+vec3(.045*a+ripple*.21,.01,.056*cos(p.x*8.+reloj)));
		float rim=pow(1.-max(dot(NORMAL,VIEW),0.),3.);
		ALBEDO+=vec3(.35,.55,.62)*(rim+.24*ripple);
		ROUGHNESS=.16;
		ALPHA=.36+rim*.4+.036*a;
	}"""
	w.water.material_override=mat

var owners={}
var bells={}
var residents={}
const CALLES_Z=[72.,89.]
const LOTES=[-37.,-27.2,-9.,1.,19.2]
func residential():
	b(self,-14,-.065,85,100,.08,34,"93cd82")
	b(self,-14,-.066,104,100,.08,12,"93cd82")
	for x in [CALLE,-18.]:
		b(self,x,-.008,83,5.6,.035,28,"8d8fa5")
		for s in [-1,1]:b(self,x+s*3.45,.003,83,1.3,.028,28,"eadbc1")
		for j in 14:b(self,x,.021,69+j*2,.12,.018,.83,"fff2b8")
	for row in 2:
		var z=CALLES_Z[row]
		b(self,-9,.021,z,66,.023,3.6,"8d8fa5")
		for s in [-1,1]:b(self,-9,.027,z+s*2.44,66,.024,1.28,"f6ddc3")
		for x in [CALLE,-18.]:
			for j in 8:b(self,x-2.38+j*.68,.044,z,.39,.015,3.23,"fff8dc")
		for j in 5:
			cottage(row*5+j,LOTES[j],z+9.7)

# Lotes que ocupa una casa modelada afuera: vecino → [modelo, x, z]
const ESPECIALES={9:["azul",22.,99.9]}
func cottage(i,x,z):
	var k=preload("res://acciones.gd").GENTE[i+3]
	var street=("Jacarandás " if i<5 else "Rosales ")+str(101+i)
	var color=TONOS[i%8]
	var depth=6.+i%2
	var width=6.
	var gate=x
	var post=Vector2(x-1.33,z-depth*.5-.67)
	var room
	if ESPECIALES.has(i):
		var lot=ESPECIALES[i]
		x=lot[1]
		z=lot[2]
		width=Importada.ancho(lot[0])
		depth=Importada.hondo(lot[0])
		gate=x-Importada.vano(lot[0])[0]
		var box=Importada.CASAS[lot[0]].buzon
		post=Vector2(x-box[0],z-box[1])
		importada(k,x,z,lot[0])
		room=node(self,x,.02,z)
		# Más lugar adentro: aparador con florero, lámpara de pie y plantas en los rincones.
		for s in [-1,1]:
			var pot=node(room,s*4.75,0,2.5)
			e(pot,0,.26,0,.62,.56,.62,"d98a5f")
			for q in 6:e(pot,.2*cos(q*1.05),.75+.12*(q%3),.2*sin(q*1.05),.34,.5,.34,["6fbf72","5aa56a","8fd07a"][q%3])
			w.solid(x+s*4.75,z+2.5,.6,.6)
		b(room,4.7,.45,-.9,.6,.9,1.7,"b06f46")
		b(room,4.7,.93,-.9,.7,.07,1.8,"fff1d6")
		for q in 3:b(room,4.38,.45,-1.45+q*.55,.04,.62,.46,"d99a68")
		e(room,4.7,1.12,-.9,.26,.34,.26,"8fd3b6")
		for q in 5:e(room,4.7+.13*cos(q*1.26),1.42,-.9+.13*sin(q*1.26),.2,.2,.2,["ff9fbe","ffd257","b98ae0"][q%3])
		w.solid(x+4.7,z-.9,.7,1.8)
		b(room,-3.4,.75,2.55,.06,1.5,.06,"8a5a40")
		e(room,-3.4,.04,2.55,.5,.08,.5,"8a5a40")
		e(room,-3.4,1.6,2.55,.62,.5,.62,"ffe9b0")
		w.solid(x-3.4,z+2.55,.4,.4)
	else:
		house(k,x,z,6.,depth,color,false,Viviendas.ORDEN[i%10])
		room=buildings.back()[0]
	var front=z-depth*.5
	e(room,0,.055,.1,3.3,.04,2.52,color)
	e(room,0,.076,.1,2.88,.035,2.12,"ffe3ba")
	for s in [-1,1]:
		var seat=node(room,s*1.88,0,1.92)
		b(seat,0,.37,0,1.38,.7,1.4,"98624a")
		e(seat,0,.79,0,1.62,.44,1.59,color)
		e(seat,0,1.22,.42,1.53,1,.58,"fff2cb")
		w.solid(x+s*1.88,z+1.92,1.5,1.55)
	var bell=prop(street,post.x,post.y,.36,.32)
	if ESPECIALES.has(i):
		# El timbre de esta casa es su buzón, con el nombre.
		b(bell,0,1.12,-.34,.78,.3,.06,"fff6e6")
		w.sign_at(bell,k,0,1.12,-.375,.0042).rotation.y=PI
	else:
		b(bell,0,.68,0,.13,1.36,.14,"966853")
		b(bell,0,1.34,0,.44,.54,.31,color)
		e(bell,0,1.33,-.18,.29,.29,.14,"ffdd78")
	sections[street]=Vector3(post.x,0,post.y-.85)
	bells[street]=k
	person(k,x,z+.36,color)
	var actor=people.back()
	owners[fronts.back()[2]]=actor[0]
	residents[k]={"actor":actor,"home":Vector3(x,.055,z+.36),"door":Vector3(gate,.055,front-.93),"ancho":width,"fondo":depth*.5,"wait":i+1.,"outside":false}

func call_home(address):
	var k=bells[address]
	# Si no está, vuelve a su casa a recibir la visita.
	if g.gente.ring(k):g.say(address+" · ¡Ya va "+k+"!")
	else:g.say(k+" · "+g.gente.donde(k)+" · ¡Ya viene!")

