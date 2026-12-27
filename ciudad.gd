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
const TONOS=["ff8786","78cfc4","ffc862","bba1e6","8bc987","8ebfee","ffaabb","f09c66"]
const DEST={"Jacarandás":Vector3(0,0,72),"Rosales":Vector3(0,0,86),"Casa":Vector3(9.6,0,4.4),"Plaza":Vector3(-5,0,26),"Súper":Vector3(-8,0,41),"Heladería":Vector3(16,0,25),"Veterinaria":Vector3(16,0,35),"Café":Vector3(16,0,48),"Calle":Vector3(9.6,0,14.5)}
var g
var h
var w
var walls=[]
var people=[]
var sections={}
var greens=[]
var wheels=[]
var bikes=[]
var checkout
var cart
var bag
var water=[]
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
func house(title,x,z,a,d,col,west):
	var base=node(self,x,0,z)
	for j in int(d):
		b(base,0,-.012,j-d/2.+.5,a,.06,.994,["ffe3c3","ffecd5"][j%2])
	var roof=node(base,0,0,0)
	b(roof,0,4.24,0,a+.46,.35,d+.42,col)
	b(roof,0,4,0,a+.28,.16,d+.25,"fff2d5")
	buildings.append([base,roof,a,d])
	for j in 4:
		var side=j%2==1
		var gate=j==(1 if west else 0)
		var length=d if side else a
		var wall=node(base,0 if not side else (-a/2. if j==1 else a/2.),0,0 if side else (-d/2. if j==0 else d/2.))
		wall.rotation.y=[PI,-PI/2.,0.,PI/2.][j]
		walls.append([wall,side,length])
		var span=(length-3.)/2. if gate else length
		for s in ([-1,1] if gate else [0]):
			var dx=s*(1.5+span*.5)
			b(wall,dx,.56,0,span,1.08,.17,col)
			b(wall,dx,3.43,0,span,1.08,.17,col)
			b(wall,dx,1.13,0,span,.12,.3,"ffefd9")
			for i in range(0,int(span)+1,2):
				b(wall,dx-span*.5+i,2,0,.14,1.93,.17,"fff2de")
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
func person(k,x,z,c,path=[],angle=PI):
	var a=prop(k,x,z)
	a.rotation.y=angle
	var skin=["e7a170","bb714d","ffcf98","8c513b"][people.size()%4]
	var hair=["583a42","332942","a85839","58373d"][people.size()%4]
	e(a,0,1.38,0,.83,.81,.74,skin)
	e(a,0,1.64,-.06,.91,.54,.79,hair)
	for i in 5:e(a,(i-2)*.13,1.6,.27,.27,.25,.22,hair)
	if people.size()%2:e(a,.29,1.91,-.07,.45,.42,.42,hair)
	else:e(a,0,1.8,.12,.94,.17,.84,c)
	e(a,0,.84,0,.74,.81,.53,c)
	e(a,0,1.,.23,.16,.16,.09,"fff6df")
	e(a,0,1.24,.345,.13,.065,.036,"9e414c")
	var arms=[]
	for s in [-1,1]:
		e(a,s*.15,1.39,.337,.078,.112,.063,"462544")
		e(a,s*.21,1.31,.305,.112,.058,.048,"f48880")
		var arm=node(a,s*.32,1,0)
		e(arm,0,-.16,0,.24,.42,.22,c)
		e(arm,0,-.35,0,.19,.21,.21,skin)
		var foot=node(a,s*.16,.61,0)
		e(foot,0,-.27,0,.29,.55,.31,"635776")
		e(foot,0,-.49,.045,.32,.21,.45,"fff2cf")
		arms.append([arm,foot])
	people.append([a,path,0,arms,k])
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
		"Pera","Tomate","Frutilla","Manzana","Naranja":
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
	house("Mercado Arcoíris",-8,52,26.,30.,"62b7af",false)
	for i in SECTORES.size():
		var key=SECTORES.keys()[i]
		var x=-16.+(i%4)*6. if i<8 else -8.
		var z=46.+floori(i/4.)*10. if i<8 else 63.
		var n=prop(key,x,z,2.55,1.26)
		sections[key]=Vector3(x,.055,z-1.45)
		racks.append(n)
		var color=TONOS[i%8]
		b(n,0,.37,0,2.49,.7,1.21,color)
		var upright=i not in [0,3]
		var rows=2 if upright else 1
		b(n,0,1.35,.6,2.46,1.75,.11,"a6dfe6" if i==1 else "d39c73")
		for j in rows:
			b(n,0,.75+j*.69,0,2.52,.1,1.24,"fff3d6")
			for t in 4:
				fruit(n,SECTORES[key][t],t*.59-.9,.81+j*.69,-.25,1.1)
				if not upright:fruit(n,SECTORES[key][t],t*.59-.9,.84,.23,1.13)
		if i in [0,3]:
			for t in 5:b(n,t*.6-1.2,.89,0,.06,.32,1.25,"b97a4c")
		if i==1:
			for s in [-1,0,1]:b(n,s*1.2,1.42,-.58,.07,1.48,.1,"f0ffff")
			b(n,0,2.1,0,2.52,.1,1.24,"cff9fa")
		if key=="Ropa nueva":
			b(n,0,2,-.25,2.4,.06,.07,"645078")
		signboard(n,key,0,2.45,.54,2.65,"fff1d8",PI)
		b(n,0,2.13,.57,.17,.34,.08,color)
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
	house(k,17,z,11.,9.,c,true)
	interior(k,z,c)
	var n=prop(k,19,z,1.46,5.)
	b(n,0,.51,0,1.48,1.02,5,c)
	b(n,0,1.04,0,1.62,.11,5.16,"fff8d2")
	for j in 5:
		if k=="Heladería":
			b(n,0,1.11,j-2,1.22,.13,.87,"bbc9cf")
			for s in [-1,1]:e(n,s*.25,1.22,j-2,.58,.37,.81,["ff8ba8","995a39","fff1dc","c39363","b0d26e"][j])
		else:fruit(n,["Pan","Medialuna","Leche","Galleta","Cafetera"][j] if k=="Café" else ["Champú","Toalla","Jabón","Cepillo","Leche"][j],0,1.12,j-2,1.42)
	sections[k]=Vector3(17.4,0,z)
	person(name,20.35,z,c,[],-PI/2)
	for j in [-1,1]:
		var seat=prop(k+str(j),14.55,z+2.63*j,1.53,1.33)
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
			b(n,0,1.24,0,.35,2.46,.4,"99624c")
			for s in [-1,1]:
				b(n,.37*s,1.85,0,.19,1.49,.18,"99624c").rotation.z=-s*.59
				for j in 4:greens.append(e(n,s*(.43+.51*cos(j)),2.98+.68*sin(j),sin(j*3.)*.59,1.9,2.13,1.84,"87be7b"))
	var pond_base=prop("Fuente",-5,28,3.,3.)
	e(pond_base,0,.25,0,3.2,.6,3.2,"f6c499")
	e(pond_base,0,.43,0,2.89,.47,2.89,"62cedf")
	for i in 9:water.append(e(pond_base,0,0,0,.11,.2,.11,"bff8ff"))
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
	b(self,-4,-.046,43,58,.04,56,"92c887")
	b(self,8.3,-.017,44,5.6,.051,50,"9795aa")
	for s in [-1,1]:
		b(self,8.3+s*3.51,.005,44,1.85,.051,50,"e8d9c3")
		w.solid(9.6+s*12.4,13.4,21.6,.13)
	w.solid(27.,14.2,6.1,.12)
	for j in 24:b(self,8.3,.024,21+j*2,.13,.023,.86,"fff4ce")
	for z in [20.55,35.1]:
		b(self,-4,.021,z,56,.034,2.57,"e9cead")
		for j in 8:b(self,5.95+j*.68,.046,z,.4,.023,2.22,"fff6d7")
	for i in 8:b(self,9.6,.03,15.25+i*.6,2.55,.035,.3,"fff4de")
	market()
	cafe("Heladería",25,"f38da9","Lola")
	cafe("Veterinaria",35,"7dc2ae","Ada")
	cafe("Café",48,"d19c7e","Bruno")
	park()
	transport()
	kitten=prop("Coco",15,35)
	animal(kitten,"e3ac6b")
	pool()
	for i in 10:splash.append(e(self,0,0,0,.16,.11,.17,"d5f8ff"))
	for n in w.close_trees:
		for m in n.get_children():
			if m is MeshInstance3D and m.scale.x>2:greens.append(m)
	for x in [-34,26]:
		for j in 13:
			e(self,x,1.12,16+j*3.31,3.7,4.1+sin(j),4.1,"68a285")
	residential()
	for a in [g.mora,g.luma]:a.rebuild()
func season(i):
	if lastseason==i:return
	lastseason=i
	for j in greens.size():
		var n=greens[j]
		n.material_override=h.paint([["feb6cb","f384a8","90cd77"],["68b076","92c962","4c9873"],["e79742","c96039","ffbf57"],["d7eff7","f5f5ff","91bbbd"]][i][j%3])
		n.visible=i!=3 or j%2==0
	for n in w.flowers:n.visible=i<2
func tick(dt,l):
	if g.vecinos:g.vecinos.tick(dt)
	neighbors_tick(dt)
	var t=g.time
	var p=g.mora.position
	season(l.state.season)
	w.water.material_override.set_shader_parameter("reloj",t)
	for i in water.size():
		var v=fmod(t+i*.28,1.)
		water[i].position=Vector3(sin(i*2.)*v,.68+3.9*v*(1.-v),cos(i*2.)*v)
	for r in people:
		var a=r[0]
		if r[1].size():
			var d=r[1][r[2]]
			if a.position.distance_to(d)<.05:r[2]=(r[2]+1)%r[1].size()
			else:
				a.rotation.y=lerp_angle(a.rotation.y,atan2(d.x-a.position.x,d.z-a.position.z),dt*6.)
				a.position=a.position.move_toward(d,dt*1.18)
				for i in 2:r[3][i][1].rotation.x=sin(t*7.)*.47*(1 if i else -1)
		r[3][0][0].rotation.x=-1.4+.36*sin(t*12) if r[4]=="Vera" and l.scanning else .12*sin(t*2)
	for pair in fronts:
		var opened=p.distance_to(pair[2].global_position)<3.2
		var owner=owners.get(pair[2])
		if not opened and pair[2].global_position.z<68:opened=h.items.Nina.position.distance_to(pair[2].global_position)<2.3
		if owner:opened=opened or owner.position.distance_to(pair[2].global_position)<2.3
		pair[0].position.x=move_toward(pair[0].position.x,(2.27 if opened else .74)*pair[1],dt*5)
	var outside=p.z>3.3 and not indoors(p)
	umbrella.visible=l.state.umbrella and outside
	for q in bikes:q.hide()
	if l.travel and outside and p.z>13.5:
		bikes[l.travel-1].show()
		g.mora.body.position.y+=.12
		for i in 2:
			g.mora.limbs[i].rotation.x=-1.19
			g.mora.limbs[2+i].rotation.x=-1.18+(.36*sin(t*8+i*PI) if l.travel==1 else 0.)
	cart.position=Vector3(1.28,0,0) if p.distance_to(sections.Caja)<.85 else Vector3(0,0,1.)
	cart.visible=l.state.cart and p.z>36 and p.z<68 and p.x<5.6
	bag.visible=l.state.bag.size()>0 and not cart.visible and g.held=="" and not w.swimming
	kitten.visible=l.state.pet or p.distance_to(Vector3(15,0,35))<17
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
func indoors(p):
	for r in buildings:
		if abs(p.x-r[0].position.x)<r[2]*.5 and abs(p.z-r[0].position.z)<r[3]*.5:return true
	return p.z<3.2
func cut(cam,focus,first):
	for r in buildings:
		var d=focus-r[0].position
		r[1].visible=first or abs(d.x)>r[2]*.5+1.85 or abs(d.z)>r[3]*.5+1.85
		if not first and r[1].visible:
			var eye=cam-r[0].position
			if abs(eye.x)<r[2]*.5 and abs(eye.z)<r[3]*.5:r[1].hide()
	for r in walls:
		var pos=r[0].global_position
		var a=cam-pos
		var d=focus-pos
		var near=abs(d.z)<r[2]*.5+2 if r[1] else abs(d.x)<r[2]*.5+2
		r[0].visible=first or not near or ((a.x*d.x>0 and abs(d.x)>.52) if r[1] else (a.z*d.z>0 and abs(d.z)>.52))
	for n in trees:
		var p=n.position+Vector3.UP*2.9
		n.visible=Geometry3D.get_closest_point_to_segment(p,cam,focus).distance_to(p)>3.18

# La pared de fondo se ve de frente desde la entrada de cada local.
func interior(k,z,col):
	var back=node(self,21.98,0,z)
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
		var light=node(self,18.8,0,z+s*2.4)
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
func residential():
	b(self,-4,-.065,85,58,.08,30,"93cd82")
	for x in [8.3,-18.]:
		b(self,x,-.008,83,5.6,.035,28,"8d8fa5")
		for s in [-1,1]:b(self,x+s*3.45,.003,83,1.3,.028,28,"eadbc1")
		for j in 14:b(self,x,.021,69+j*2,.12,.018,.83,"fff2b8")
	for row in 2:
		var z=72+14*row
		b(self,-4,.021,z,56,.023,3.6,"8d8fa5")
		for s in [-1,1]:b(self,-4,.027,z+s*2.44,56,.024,1.28,"f6ddc3")
		for x in [8.3,-18.]:
			for j in 8:b(self,x-2.38+j*.68,.044,z,.39,.015,3.23,"fff8dc")
		for j in 5:
			cottage(row*5+j,[-26.7,-11.,-4.,3.,18.2][j],z+8)

func cottage(i,x,z):
	var k=preload("res://acciones.gd").GENTE[i+3]
	var street=("Jacarandás " if i<5 else "Rosales ")+str(101+i)
	var color=TONOS[i%8]
	var depth=6.+i%2
	house(k,x,z,6.,depth,color,false)
	var roof=buildings.back()[1]
	var front=z-depth*.5
	var tile=["71618d","bc645a","507a88"][i%3]
	for side in [-1,1]:
		var slope=node(roof,side*1.65,4.83,0)
		b(slope,0,0,0,3.67,.21,depth+.72,tile)
		slope.rotation.z=-side*.41
		for j in int(depth):b(slope,0,.105,j-depth*.5+.5,3.67,.07,.09,"edac89" if i%3==1 else "9394b9")
	for j in 6:b(roof,0,4.42+j*.2,0,5.7-j*.94,.21,depth+.1,"fff0ce")
	if i%2:b(roof,1.95,5.17,1,.64,1.45,.7,"ad665d")
	if i%5 in [0,4]:
		var tree=node(self,x+(-3.9 if i%5==0 else 3.9),0,z-3)
		trees.append(tree)
		w.solid(tree.position.x,tree.position.z,.52,.52)
		b(tree,0,1.4,0,.43,2.8,.43,"8c594b")
		for j in 7:
			var leaf=e(tree,cos(j)*.72,2.94+.47*sin(j*2),sin(j)*.79,2.,2.17,2.1,"91bd5f")
			greens.append(leaf)
	var room=buildings.back()[0]
	e(room,0,.055,.1,3.3,.04,2.52,color)
	e(room,0,.076,.1,2.88,.035,2.12,"ffe3ba")
	for s in [-1,1]:
		var seat=node(room,s*1.88,0,1.92)
		b(seat,0,.37,0,1.38,.7,1.4,"98624a")
		e(seat,0,.79,0,1.62,.44,1.59,color)
		e(seat,0,1.22,.42,1.53,1,.58,"fff2cb")
		w.solid(x+s*1.88,z+1.92,1.5,1.55)
		var planter=node(room,s*2.36,0,-depth*.5-.33)
		b(planter,0,.43,0,1.14,.7,.55,"b66e52")
		w.solid(x+s*2.36,front-.33,1.14,.55)
		for j in 4:
			var dx=(j-1.5)*.26
			e(planter,dx,.89,0,.36,.46,.39,"53996e")
			e(planter,dx,1.1+.08*sin(j),0,.29,.24,.3,["fff1ac","ff88ae"][j%2])
	for j in 3:b(room,0,.024,-depth*.5-.43-j*.65,1.94,.04,.56,"fff1ce")
	var bell=prop(street,x-1.33,front-.67,.36,.32)
	b(bell,0,.68,0,.13,1.36,.14,"966853")
	b(bell,0,1.34,0,.44,.54,.31,color)
	e(bell,0,1.33,-.18,.29,.29,.14,"ffdd78")
	sections[street]=Vector3(x-1.33,0,front-1.52)
	bells[street]=k
	person(k,x,z+.36,color)
	var actor=people.back()
	owners[fronts.back()[2]]=actor[0]
	residents[k]={"actor":actor,"home":Vector3(x,.055,z+.36),"door":Vector3(x,.055,front-.93),"wait":i+1.,"outside":false}

func call_home(address):
	var k=bells[address]
	var r=residents[k]
	r.outside=true
	r.wait=16.
	r.actor[1]=[r.door]
	g.sound.play("timbre")
	g.say(address+" · ¡Ya va "+k+"!")

func neighbors_tick(dt):
	for k in residents:
		var r=residents[k]
		var a=r.actor
		var n=a[0]
		var goal=r.door if r.outside else r.home
		if n.position.distance_to(goal)>.05:continue
		a[1]=[]
		n.rotation.y=PI
		for pair in a[3]:pair[1].rotation.x=0
		if g.sheet and n.position.distance_to(g.mora.position)<3:continue
		r.wait-=dt
		if r.wait>0:continue
		if not r.outside and (g.rain or g.hour<8 or g.hour>20):continue
		r.outside=not r.outside
		r.wait=5.+float(k.length())
		a[1]=[r.door if r.outside else r.home]
