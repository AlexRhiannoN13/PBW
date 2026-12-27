extends RefCounted
# Todo lo que Mora hace en casa se juega con las manos, igual que cocinar.
# Una tarea es una lista de pasos; cada paso, un gesto. Sumar una tarea nueva
# es sumar una entrada acá y llamar g.chef.play("Nombre", al_terminar).
# "abajo" deja a Mora a la vista y juega el gesto en una lámina chica.
const TAREAS={
	"Comer pizza":{"abajo":true,"pasos":[["¡A comer!",{"g":"porciones"}]]},
	"Plantar":{"pasos":[
		["El pocito",{"g":"frotar","sobre":"tierra","con":"palita","deja":"pozo"}],
		["Las semillas",{"g":"echar","cosas":["semilla","semilla","semilla","semilla"],"en":"tierra"}],
		["Tapar",{"g":"frotar","sobre":"tierra","con":"palita","saca":"pozo"}]]},
	"Cuidar la planta":{"pasos":[
		["¡Fuera, bichitos!",{"g":"tocar","que":"bicho","n":6}],
		["Más agua",{"g":"frotar","sobre":"planta","con":"regadera","saca":"seco"}]]},
	"Cosechar":{"pasos":[
		["¡A juntar!",{"g":"tocar","que":"fruto","n":6}],
		["A la cocina",{"g":"llevar","cosa":"*cosecha","a":"canasto"}]]},
	"Jarrón":{"pasos":[
		["Amasar la arcilla",{"g":"amasar"}],
		["Darle forma",{"g":"revolver","en":"torno"}],
		["Pintarlo",{"g":"frotar","sobre":"jarron","con":"pincel","deja":"pintura"}],
		["Al horno",{"g":"perilla","con":"horno"}]]},
	"Collar":{"pasos":[
		["Las cuentas",{"g":"echar","cosas":["cuenta","cuenta","cuenta","cuenta","cuenta","cuenta"],"en":"hilo"}],
		["¡Brillos!",{"g":"tocar","que":"estrella","n":5}]]},
	"Robot":{"pasos":[
		["Las piezas",{"g":"echar","cosas":["cabeza","brazo","brazo","rueda","rueda"],"en":"robot"}],
		["Dar cuerda",{"g":"perilla","con":"robot"}],
		["¡Despierta!",{"g":"tocar","que":"estrella","n":4}]]},
	"Barrilete":{"pasos":[
		["Doblar el papel",{"g":"doblar"}],
		["Pintarlo",{"g":"frotar","sobre":"papel","con":"pincel","deja":"pintura"}],
		["La cola",{"g":"echar","cosas":["moñito","moñito","moñito"],"en":"barrilete"}],
		["¡A volar!",{"g":"tocar","que":"estrella","n":5}]]},
	"Castillo de arena":{"pasos":[
		["Arena mojada",{"g":"amasar"}],
		["Levantar las torres",{"g":"tocar","que":"estrella","n":5}],
		["Decorarlo",{"g":"echar","cosas":["cuenta","cuenta","moñito","moñito"],"en":"castillo"}]]},
	"Pochoclos":{"pasos":[
		["El maíz",{"g":"echar","cosas":["maiz","maiz","maiz"],"en":"olla"}],
		["¡Fuego!",{"g":"perilla","con":"olla"}],
		["¡Pop, pop!",{"g":"tocar","que":"pochoclo","n":10}],
		["Al balde",{"g":"llevar","cosa":"pochoclo","a":"balde"}]]},
	"Bañarse":{"pasos":[
		["Abrir el agua",{"g":"perilla","con":"canilla"}],
		["Juguetes al agua",{"g":"echar","cosas":["pato","barco","pelota"],"en":"bañera"}],
		["Espuma",{"g":"frotar","sobre":"mora","con":"esponja","deja":"espuma"}],
		["¡Burbujas!",{"g":"tocar","que":"burbuja","n":8}],
		["Enjuagar",{"g":"frotar","sobre":"mora","con":"ducha","saca":"espuma"}],
		["Secarse",{"g":"frotar","sobre":"mora","con":"toalla","saca":"gota"}]]},
	"Dientes":{"pasos":[
		["Pasta",{"g":"llevar","cosa":"pasta","a":"cepillo"}],
		["Cepillar",{"g":"frotar","sobre":"dientes","con":"cepillo","saca":"mancha"}],
		["Enjuagar",{"g":"llevar","cosa":"vaso_agua","a":"boca"}]]},
	"Peinarse":{"pasos":[
		["Peinar",{"g":"frotar","sobre":"mora","con":"peine","saca":"nudo"}],
		["La flor",{"g":"llevar","cosa":"flor","a":"mora_chica"}]]},
	"Lavar platos":{"pasos":[
		["Detergente",{"g":"echar","cosas":["Detergente"],"en":"pileta"}],
		["Fregar",{"g":"frotar","sobre":"plato","con":"esponja","saca":"mancha"}],
		["Enjuagar",{"g":"frotar","sobre":"plato","con":"ducha","saca":"espuma"}],
		["Escurrir",{"g":"llevar","cosa":"plato","a":"escurridor"}]]},
	"Cargar ropa":{"pasos":[["Cargar",{"g":"echar","cosas":["*prenda","media","media"],"en":"lavarropas"}]]},
	"Detergente":{"pasos":[["Detergente",{"g":"echar","cosas":["Detergente"],"en":"lavarropas"}]]},
	"Lavado":{"pasos":[["Cerrar",{"g":"puerta","abre":false,"con":"lavarropas"}],["Lavar",{"g":"perilla","con":"lavarropas"}]]},
	"Sacar ropa":{"pasos":[["Al canasto",{"g":"llevar","cosa":"*prenda","a":"canasto"}]]},
	"Tender":{"pasos":[["Colgar",{"g":"echar","cosas":["*prenda","media","media"],"en":"soga"}],["Broches",{"g":"tocar","que":"broche","n":4}]]},
	"Recoger ropa":{"pasos":[["Recoger",{"g":"llevar","cosa":"*prenda","a":"canasto"}]]},
	"Doblar":{"pasos":[["Doblar",{"g":"doblar"}]]},
	"Guardar ropa":{"pasos":[["Guardar",{"g":"llevar","cosa":"*prenda","a":"placard"}]]},
	"Ordenar":{"pasos":[
		["Los juguetes",{"g":"echar","cosas":["pelota","pato","bloque","Osito","barco","bloque"],"en":"baul"}],
		["Los libros",{"g":"echar","cosas":["libro","libro","libro"],"en":"estante"}],
		["Barrer",{"g":"frotar","sobre":"piso","con":"escoba","saca":"polvo"}],
		["¡Brillante!",{"g":"tocar","que":"estrella","n":6}]]},
	"Dormir":{"pasos":[
		["Cerrar la cortina",{"g":"puerta","abre":true,"con":"cortina"}],
		["Arroparse",{"g":"puerta","abre":false,"con":"manta"}],
		["Contar ovejas",{"g":"tocar","que":"oveja","n":5}],
		["Apagar la luz",{"g":"tocar","que":"lampara","n":1}]]},
	"Pesas":{"abajo":true,"pasos":[["Arriba y abajo",{"g":"pesas"}]]},
	"Cinta":{"abajo":true,"pasos":[["Un pie, otro pie",{"g":"pasos","n":20}]]},
	"Pedales":{"abajo":true,"pasos":[["Pedalear",{"g":"revolver","en":"pedal"}]]},
	"Yoga":{"abajo":true,"pasos":[["Seguir la estrella",{"g":"seguir"}]]},
	"Rebote":{"abajo":true,"pasos":[["¡Boing!",{"g":"amasar","en":"pelota"}]]},
	"Bolsa":{"abajo":true,"pasos":[["¡Pum, pum!",{"g":"amasar","en":"bolsa"}]]},
	"Regar":{"pasos":[["Regar",{"g":"frotar","sobre":"planta","con":"regadera","saca":"seco"}],["¡Creció!",{"g":"tocar","que":"estrella","n":4}]]},
	"Baile":{"abajo":true,"pasos":[["¡A bailar!",{"g":"pasos","n":16,"baile":true}]]}}
const PROPIOS=["porciones","tocar","pesas","pasos","seguir","doblar"]
var c
var g
var side=0
var up=false
var held=-1
var hop=0.

func skin():return Color(g.city.TONOS[0]) if g==null else g.vida.skin_color()

func begin():
	side=0
	up=false
	held=-1
	hop=0.
	match c.info.g:
		"porciones":
			for i in 6:c.marks.append({"ok":i>=g.vida.state.slices,"p":Vector2.from_angle((i+.5)*TAU/6.)*38.})
		"tocar":
			var n=c.info.n
			for i in n:
				var p=Vector2.from_angle(i*2.4+.6)*(18.+i*7.)
				if c.info.que=="broche":p=Vector2(-54+i*36,-24)
				if c.info.que=="fruto":p=Vector2([-52,-18,20,54,-34,36][i],[-22,-44,-40,-16,16,20][i])
				if c.info.que=="lampara":p=Vector2(0,-6)
				if c.info.que=="oveja":p=Vector2(-72+i*36,22 if i%2 else -14)
				c.marks.append({"p":p,"ok":false,"t":0.})
		"doblar":
			for i in 3:c.marks.append({"ok":false,"p":Vector2.ZERO})

func own():return c.info.g in PROPIOS

func target():return Vector2(46.*sin(c.progress*TAU*1.5+.5),30.*cos(c.progress*TAU*2.))

func down():
	var p=c.point
	match c.info.g:
		"porciones":
			if g.vida.slicing>0.:return
			var best=-1
			for i in 6:
				if not c.marks[i].ok and c.marks[i].p.distance_to(p)<34. and (best<0 or c.marks[i].p.distance_to(p)<c.marks[best].p.distance_to(p)):best=i
			if best>=0:take(best)
		"tocar":
			for m in c.marks:
				if not m.ok and m.p.distance_to(p)<(40. if c.info.que=="lampara" else 21.):
					pop(m)
					return
		"pasos":
			var way=-1 if p.x<0 else 1
			if way==side:return
			step(way)

func step(way):
	side=way
	hop=1.
	c.puff(Vector2(way*42.,24),"ffe08a",5)
	g.sound.play("clic" if c.info.has("baile") else "paso")
	c.gain(1.001/c.info.n)

func pop(m):
	m.ok=true
	m.t=1.
	c.puff(m.p,{"pochoclo":"fff6d8","burbuja":"dff6ff","oveja":"ffffff","estrella":"ffe27a"}.get(c.info.que,"ffd9a0"),9)
	g.sound.play("timbre" if c.info.que in ["estrella","lampara"] else "clic")
	c.gain(1.001/c.marks.size())

func take(i):
	c.marks[i].ok=true
	c.marks[i].t=1.
	held=i
	g.vida.take_slice(i)

func drag():
	var p=c.point
	match c.info.g:
		"pesas":
			if (p.y<-22. and not up) or (p.y>22. and up):
				up=not up
				if up:g.sound.play("clic")
				c.gain(1.001/12.)
		"tocar":
			if c.info.que in ["burbuja","estrella","pochoclo","fruto"]:
				for m in c.marks:
					if not m.ok and m.p.distance_to(p)<15.:pop(m)
		"doblar":
			if c.stroke>52.:
				for m in c.marks:
					if m.ok:continue
					m.ok=true
					c.squash=1.
					c.stroke=-1000.
					g.sound.play("pasto")
					c.gain(1.001/3.)
					break

func auto(dt):
	match c.info.g:
		"porciones":
			if g.vida.slicing<=0.:
				for i in 6:
					if not c.marks[i].ok:take(i);return
		"tocar":
			if fmod(c.clock,.25)<dt:
				for m in c.marks:
					if not m.ok:pop(m);return
		"doblar":
			if fmod(c.clock,.5)<dt:
				for m in c.marks:
					if not m.ok:m.ok=true;c.squash=1.;c.gain(1.001/3.);return
		"pasos":
			if fmod(c.clock,.3)<dt:step(1 if side<1 else -1)
		"pesas":
			if fmod(c.clock,.35)<dt:up=not up;c.gain(1.001/12.)
		"seguir":
			c.point=target()
			c.gain(dt/4.)

func tick(dt):
	hop=move_toward(hop,0.,dt*4.)
	for m in c.marks:
		if m.has("t"):m.t=move_toward(m.t,0.,dt*2.5)
	if c.info.g=="seguir" and c.finger>=0 and c.point.distance_to(target())<30.:c.gain(dt/6.)
	if c.info.g=="porciones" and held>=0 and g.vida.slicing<=0.:
		held=-1
		if g.vida.state.slices<=0:c.gain(1.)
		else:c.progress=1.-g.vida.state.slices/6.
	# Cuánto se está moviendo Mora: sigue al dedo y no corre sola.
	var busy=c.finger>=0 and c.idle<.6 or c.helper or hop>0.
	c.effort=move_toward(c.effort,1. if busy else 0.,dt*(6. if busy else 1.6))

# Dibujo

func face(p,r):
	var hair=g.vida.hair_color()
	# Cola de pelo alta con colita rosa, como el modelo 3D.
	for q in [[.62,-1.12,.42],[1.06,-.86,.42],[1.26,-.38,.38],[1.24,.1,.3]]:c.blob(p+Vector2(q[0],q[1])*r,r*q[2],hair)
	c.blob(p+Vector2(0,-.12*r),r*1.08,hair)
	c.disc(p+Vector2(0,.12*r),r*.92,skin(),.94)
	for s in [-1,1]:
		c.disc(p+Vector2(s*.36*r,.12*r),r*.12,"3a2433")
		c.disc(p+Vector2(s*.36*r+r*.04,.07*r),r*.04,"ffffff")
		c.disc(p+Vector2(s*.58*r,.4*r),r*.15,Color("ff7f8f99"),.7)
	c.draw_arc(p+Vector2(0,.3*r),r*.24,.35,PI-.35,18,Color("3a2433"),r*.07,true)
	# Flequillo
	for i in 5:c.disc(p+Vector2((i-2)*.34*r,-.62*r),r*.3,hair,.8)
	for i in 3:c.disc(p+Vector2(.4+.17*i,-1.06+.13*i)*r,r*.15,"ff7fb8")

func flower(p,r):
	for i in 5:c.disc(p+Vector2.from_angle(i*TAU/5.-PI/2)*r,r*.72,"fff4d8")
	c.disc(p,r*.62,"ffb23e")

func crop():
	var k=g.huerta.plots[g.huerta.current].k
	return k if k!="" else "Frutilla"

func popcorn(p,r):
	for i in 4:c.disc(p+Vector2.from_angle(i*TAU/4.+.5)*r*.48,r*.62,"e8c98a")
	for i in 4:c.disc(p+Vector2.from_angle(i*TAU/4.+.5)*r*.48,r*.5,"fff8e2")
	c.disc(p,r*.42,"ffe9a8")

func potwidth(y):return lerpf(22.,52.,sin(clampf((y+66.)/138.,0.,1.)*PI*.86)) if y>-66. and y<72. else 0.
func pottery(p,s,color):
	var pts=PackedVector2Array()
	for side in [1,-1]:
		for i in 19:
			var y=lerpf(-64.,70.,i/18. if side>0 else 1.-i/18.)
			pts.append(p+Vector2(side*potwidth(y),y)*s)
	c.draw_colored_polygon(pts,Color(color))
	pts.append(pts[0])
	c.draw_polyline(pts,Color("5a3168"),3.,true)
	c.blob(p+Vector2(0,-64)*s,22.*s,Color(color).darkened(.2),.3)
func kite(p,r):
	var pts=PackedVector2Array([p+Vector2(0,-r),p+Vector2(r,0),p+Vector2(0,r),p+Vector2(-r,0)])
	c.draw_colored_polygon(pts,Color("fff6de"))
	pts.append(pts[0])
	c.draw_polyline(pts,Color("5a3168"),3.,true)
	c.draw_line(p+Vector2(0,-r),p+Vector2(0,r),Color("c98354"),3.)
	c.draw_line(p+Vector2(-r,0),p+Vector2(r,0),Color("c98354"),3.)
func robot(n,p,s):
	c.plank(Rect2(p+Vector2(-26,-22)*s,Vector2(52,46)*s),"6fd0ff",8)
	c.star(p+Vector2(0,2)*s,10.*s,"ffd257")
	if n>0:prop("cabeza",p+Vector2(0,-42)*s,s)
	for i in 2:
		if n>1+i:prop("brazo",p+Vector2(37*(i*2-1),0)*s,s)
		if n>3+i:prop("rueda",p+Vector2(16*(i*2-1),32)*s,s)

func bush():
	c.plank(Rect2(-70,50,140,34),"c98354",8)
	for j in 9:c.blob(Vector2(-60+(j%5)*30,34-floori(j/5.)*44-(j%2)*14),31.,"6fbf72" if j%2 else "8fd07a")
	for j in 5:c.disc(Vector2(-48+j*24,24-(j%2)*36),24.,"7cc878")

func soil():
	c.plank(Rect2(-92,-50,184,130),"c98354",14)
	c.plank(Rect2(-82,-40,164,110),"8f6446",10)
	for i in 3:c.plank(Rect2(-76,-28+i*34,152,12),"7a5138",6,false)

func bubbles(p,n,r):
	for i in n:
		var q=p+Vector2.from_angle(i*2.4)*r*sqrt((i+.5)/n)
		c.disc(q,6.+i%3*2.,"ffffff")
		c.disc(q+Vector2(-1.5,-1.5),2.4,"d6f1ff")

func tool(k,p):
	match k:
		"esponja":
			c.plank(Rect2(p-Vector2(17,12),Vector2(34,24)),"ffd257",7)
			c.plank(Rect2(p-Vector2(17,12),Vector2(34,8)),"6fc79b",4,false)
			for i in 3:c.disc(p+Vector2(-14+i*14,14),5.,"ffffff")
		"ducha":
			c.draw_line(p+Vector2(0,-20),p+Vector2(26,-58),Color("5a3168"),9.,true)
			c.draw_line(p+Vector2(0,-20),p+Vector2(26,-58),Color("c7cfdf"),5.,true)
			c.blob(p+Vector2(0,-18),18.,"c7cfdf",.5)
			for i in 9:
				var x=-14.+i*3.5
				c.draw_line(p+Vector2(x,-8+fposmod(c.clock*90.+i*13.,26.)),p+Vector2(x,-1+fposmod(c.clock*90.+i*13.,26.)),Color("7fd2ff"),2.4,true)
		"toalla":
			c.plank(Rect2(p-Vector2(22,16),Vector2(44,34)),"ff9fbe",7)
			for i in 3:c.draw_line(p+Vector2(-18,-8+i*9),p+Vector2(18,-8+i*9),Color("ffe3ec"),2.4)
		"cepillo":
			c.plank(Rect2(p+Vector2(-8,-5),Vector2(74,10)),"7fc4ff",5)
			c.plank(Rect2(p+Vector2(-10,-14),Vector2(26,10)),"ffffff",3)
		"peine":
			c.plank(Rect2(p+Vector2(-22,-14),Vector2(44,12)),"ff8fb7",5)
			for i in 7:c.draw_line(p+Vector2(-18+i*6,-3),p+Vector2(-18+i*6,12),Color("ff8fb7"),3.4,true)
		"regadera":
			c.plank(Rect2(p+Vector2(2,-44),Vector2(40,34)),"7fc4ff",7)
			c.draw_line(p+Vector2(4,-24),p+Vector2(-16,-34),Color("7fc4ff"),8.,true)
			c.draw_arc(p+Vector2(42,-28),12.,-PI/2,PI/2,16,Color("4f8fe8"),5.,true)
			for i in 5:
				var y=fposmod(c.clock*80.+i*11.,34.)
				c.draw_line(p+Vector2(-22+i*3,-30+y),p+Vector2(-23+i*3,-24+y),Color("5fbdf5"),2.4,true)
		"palita":
			c.draw_line(p+Vector2(4,-8),p+Vector2(26,-50),Color("5a3168"),10.,true)
			c.draw_line(p+Vector2(4,-8),p+Vector2(26,-50),Color("ff8fb7"),6.,true)
			c.blob(p,14.,"c7cfdf",1.2)
		"pincel":
			c.draw_line(p,p+Vector2(32,-56),Color("5a3168"),9.,true)
			c.draw_line(p,p+Vector2(32,-56),Color("ffbe4d"),5.,true)
			c.blob(p,9.,"ff8fb7",1.2)
		"escoba":
			c.draw_line(p,p+Vector2(30,-84),Color("5a3168"),9.,true)
			c.draw_line(p,p+Vector2(30,-84),Color("dba06b"),5.,true)
			c.plank(Rect2(p+Vector2(-20,-8),Vector2(40,24)),"ffd257",5)
			for i in 5:c.draw_line(p+Vector2(-15+i*7.5,0),p+Vector2(-17+i*8.5,15),Color("d99a3a"),2.,true)

func rub():
	match c.info.sobre:
		"mora":
			c.disc(Vector2(0,66),88.,"9fd8f2",.36)
			c.plank(Rect2(-34,34,68,60),skin(),24)
			face(Vector2(0,-8),50.)
			c.disc(Vector2(0,100),84.,"d9f3ff",.3)
		"dientes":
			c.blob(Vector2(0,6),82.,"ff9aa8",.74)
			c.disc(Vector2(0,6),68.,"8c3550",.68)
			for i in 6:
				c.plank(Rect2(-54+i*18.4,-32,17,30),"ffffff",6,false)
				c.plank(Rect2(-54+i*18.4,14,17,28),"ffffff",6,false)
			c.disc(Vector2(0,42),30.,"ff7f96",.4)
		"plato":
			c.disc(Vector2(0,14),86.,"5a3168",.82)
			c.disc(Vector2(0,12),83.,"8fd6f7",.82)
			c.blob(Vector2(0,4),64.,"ffffff",.9)
			c.disc(Vector2(0,4),46.,"e9e1f8",.9)
		"planta":
			c.plank(Rect2(-92,-84,184,172),"dff3ff",12,false)
			c.plank(Rect2(-44,34,88,50),"ff9d8a",9)
			c.plank(Rect2(-50,26,100,16),"ffc0b0",6)
			var u=c.progress
			for i in 7:
				var way=Vector2.from_angle(-PI*.5+(i-3)*lerpf(.62,.42,u))
				c.draw_line(Vector2(0,28),Vector2(0,28)+way*lerpf(44.,82.,u),Color("5aa56a"),6.,true)
				c.blob(Vector2(0,28)+way*lerpf(46.,86.,u),lerpf(8.,14.,u),"8fd07a" if i%2 else "6fbf72")
				if u>.6:flower(Vector2(0,28)+way*86.,6.*(u-.4)/.6)
		"tierra":soil()
		"jarron":
			c.disc(Vector2(0,72),60.,"5a316833",.25)
			pottery(Vector2(0,8),1.,"e0a479")
		"papel":kite(Vector2(0,2),72.)
		"piso":
			for j in 5:c.plank(Rect2(-92,-76+j*32,184,31),["f3c79c","eab98a"][j%2],3,false)
	for i in c.marks.size():
		var m=c.marks[i]
		var kind=c.info.get("deja","") if m.ok else c.info.get("saca","")
		match kind:
			"espuma":bubbles(m.p,5,11.)
			"gota":
				c.disc(m.p+Vector2(0,2),5.,"5fbdf5",1.2)
				c.disc(m.p+Vector2(-1.4,1),1.6,"ffffff")
			"mancha":c.disc(m.p,9.,Color("b98048bb"),.8)
			"nudo":c.draw_arc(m.p+Vector2(0,-26),6.,0,TAU*.8,14,Color("8a5a66"),3.,true)
			"seco":c.disc(m.p+Vector2(0,6),4.,Color("b9a07acc"))
			"pintura":
				var inside=absf(m.p.x)<potwidth(m.p.y-8) if c.info.sobre=="jarron" else absf(m.p.x)+absf(m.p.y-2)<66.
				if inside:c.disc(m.p,12.,["ff8fb7","ffd257","8fd3b6","9fb8ff","c9a9ec"][i%5])
			"pozo":
				c.disc(m.p,10.,"5f3d2c",.6)
				c.disc(m.p+Vector2(0,2),7.,"46291d",.6)
			"polvo":
				for j in 3:c.disc(m.p+Vector2.from_angle(j*2.1+i)*6.,5.,"b9a99a",.7)
	tool(c.info.con,c.point if c.finger>=0 else Vector2(58,-34)+Vector2(4,3)*sin(c.clock*3.))

func piece(p,i,r,tilt=0.):
	var pts=PackedVector2Array([Vector2.ZERO])
	var inner=PackedVector2Array([Vector2.ZERO])
	var a0=i*TAU/6.+.035+tilt
	for j in 9:
		var d=Vector2.from_angle(a0+j*(TAU/6.-.07)/8.)
		pts.append(d*r)
		inner.append(d*r*.84)
	var at=func(list):
		var out=PackedVector2Array()
		for q in list:out.append(q+p)
		return out
	var cake=g.vida.round_food()=="Torta de frutillas"
	c.draw_colored_polygon(at.call(pts),Color("f0bd72" if cake else "e09a4c"))
	c.draw_colored_polygon(at.call(inner),Color("fff4e6" if cake else "ffd766"))
	var loop=at.call(pts)
	loop.append(loop[0])
	c.draw_polyline(loop,Color("5a3168"),2.4,true)
	if cake:
		c.food("Frutilla",p+Vector2.from_angle(a0+.5)*r*.58,r*.42)
		return
	for j in 3:
		var d=Vector2.from_angle(a0+[.28,.72,.5][j])*r*[.62,.64,.34][j]
		c.disc(p+d,r*.115,"d5493c")
		c.disc(p+d-Vector2(1,1),r*.05,"ee7a63")
	c.disc(p+Vector2.from_angle(a0+.5)*r*.72,r*.05,"6fae55")

func scene():
	match c.info.g:
		"frotar":rub()
		"porciones":
			c.blob(Vector2(0,2),84.,"dba06b",.97)
			c.disc(Vector2(0,2),76.,"e9b783",.97)
			for i in 6:
				if not c.marks[i].ok:piece(Vector2.from_angle((i+.5)*TAU/6.)*(3.+(2.*sin(c.clock*4.+i) if held<0 else 0.)),i,68.)
			if held>=0 and c.marks[held].t>0.:
				# La porción sube hacia Mora y el queso se estira.
				var u=1.-c.marks[held].t
				var q=Vector2.from_angle((held+.5)*TAU/6.)*8.+Vector2(0,-130.*u*u)
				for s in 3:c.draw_line(Vector2((s-1)*9,0),q+Vector2((s-1)*6,12),Color("ffe27a"),maxf(.6,5.*(1.-u)),true)
				piece(q,held,68.)
		"tocar":touches()
		"doblar":
			var n=c.marks.filter(func(m):return m.ok).size()
			c.prop("mesa",Vector2(0,60),2.4)
			var w=[128.,84.,84.,58.][n]
			var h=[104.,104.,56.,40.][n]*(1.-.12*c.squash)
			c.plank(Rect2(-w*.5,40-h,w,h),"ff9fbe",9)
			if n<2:c.disc(Vector2(0,40-h),15.,"fff7ff",.6)
			for i in n:c.draw_line(Vector2(-w*.5+5,40-h+(i+1)*h/(n+1.)),Vector2(w*.5-5,40-h+(i+1)*h/(n+1.)),Color("ffd9e5"),2.6,true)
			flower(Vector2(0,40-h*.45),8.)
		"pesas":
			var y=lerpf(34.,-34.,smoothstep(0.,1.,absf(sin(c.clock*2.))) if c.finger<0 else clampf((44.-c.point.y)/88.,0.,1.))
			for s in [-1,1]:
				c.draw_line(Vector2(s*70,-52),Vector2(s*70,52),Color("ddcdf2"),7.,true)
				c.disc(Vector2(s*70,-52),7.,"ffbe4d")
				c.disc(Vector2(s*70,52),7.,"6fd6a4")
			c.plank(Rect2(-58,y-6,116,12),"a9b4cc",5)
			for s in [-1,1]:
				c.plank(Rect2(s*52-9,y-28,18,56),"ff8f7a",7)
				c.plank(Rect2(s*68-6,y-20,12,40),"ffc25c",5)
		"pasos":
			for s in [-1,1]:
				var on=side==s and hop>0.
				var next=side!=s
				var p=Vector2(s*44,8+(5. if on else 0.))
				c.blob(p,37.,"6fd6a4" if on else ("ffd257" if next else "e6d7f7"),.92)
				if c.info.has("baile"):
					c.star(p,20.,"ffffff")
				else:
					c.disc(p+Vector2(0,4),13.,"ffffff",1.25)
					for i in 4:c.disc(p+Vector2(-10.5+i*7,-15+absf(i-1.2)*2.),3.6,"ffffff")
		"seguir":
			for i in 24:c.disc(Vector2(46.*sin(i/24.*TAU*1.5+.5),30.*cos(i/24.*TAU*2.)),2.4,"ddcdf2")
			var p=target()
			var near=c.finger>=0 and c.point.distance_to(p)<30.
			c.disc(p,25.+2.*sin(c.clock*5.),Color("8be0c466") if near else Color("ffd25766"))
			c.star(p,17.,"ffbe4d")

func touches():
	match c.info.que:
		"oveja":
			c.plank(Rect2(-92,-84,184,172),"4a4a86",12,false)
			for i in 14:c.disc(Vector2(-84+fmod(i*47.,170.),-76+fmod(i*29.,70.)),1.6+i%2,"ffe9a8")
			c.disc(Vector2(66,-60),13.,"ffe9a8")
			c.plank(Rect2(-92,50,184,38),"5f9e78",12,false)
			for i in 6:c.disc(Vector2(-75+i*30,54),17.,"5f9e78",.5)
			c.draw_line(Vector2(-90,52),Vector2(90,52),Color("e9c9a0"),5.,true)
			for i in 7:c.draw_line(Vector2(-78+i*26,34),Vector2(-78+i*26,70),Color("e9c9a0"),5.,true)
		"broche":
			c.draw_line(Vector2(-92,-30),Vector2(92,-30),Color("dba06b"),4.,true)
			c.food(c.garment(),Vector2(0,14),92.)
		"lampara":
			c.plank(Rect2(-92,-84,184,172),"4a4a86" if c.progress>0. else "ffe6b8",12,false)
			c.plank(Rect2(-50,56,100,16),"dba06b",5)
			c.draw_line(Vector2(0,56),Vector2(0,10),Color("8a5a66"),7.,true)
			if c.progress<=0.:c.disc(Vector2(0,-8),62.+2.*sin(c.clock*3.),Color("fff2a866"))
			c.blob(Vector2(0,-8),34.,"a9a2d8" if c.progress>0. else "ffd257",.86)
			c.disc(Vector2(0,14),35.,"fff7ff",.24)
		"estrella":
			face(Vector2(0,10),44.)
		"burbuja":
			c.disc(Vector2(0,66),88.,"9fd8f2",.36)
			face(Vector2(0,22),36.)
			bubbles(Vector2(0,60),16,58.)
	for i in c.marks.size():
		var m=c.marks[i]
		var p=m.p+Vector2(2.*sin(c.clock*2.+i),3.*cos(c.clock*2.4+i))
		if m.ok and m.t<=0. and c.info.que!="broche" and c.info.que!="oveja":continue
		match c.info.que:
			"burbuja":
				var r=15.+i%3*3.+10.*m.t
				c.disc(p,r,Color(.75,.93,1.,.55*(1.-m.t)))
				c.draw_arc(p,r,0,TAU,32,Color(1,1,1,1.-m.t),2.4,true)
				c.disc(p+Vector2(-r*.35,-r*.35),r*.2,Color(1,1,1,1.-m.t))
			"estrella":c.star(p,14.+8.*m.t,"ffd257")
			"bicho":
				c.blob(p,11.+4.*m.t,"ff6f6f",.85)
				c.disc(p+Vector2(0,-9),5.,"4a3350")
				for s in [-1,1]:c.disc(p+Vector2(s*4.5,1),2.4,"4a3350")
			"fruto":
				if i==0:bush()
				c.food(crop(),p,38.+14.*m.t)
			"pochoclo":popcorn(p-Vector2(0,absf(sin(c.clock*5.+i*1.7))*12.),13.+9.*m.t)
			"broche":
				c.plank(Rect2(m.p.x-5,-44 if not m.ok else -36,10,26),"ffbe4d" if m.ok else "ffe6b0",3)
			"oveja":
				var q=m.p+Vector2(0,-26.*sin(PI*m.t)+(3.*sin(c.clock*3.+i) if not m.ok else 0.))
				for j in 6:c.disc(q+Vector2.from_angle(j*TAU/6.)*8.,7.,"ffffff" if not m.ok else "fff0b8")
				c.disc(q,10.,"ffffff" if not m.ok else "fff0b8")
				c.disc(q+Vector2(12,-2),6.4,"5a4a58")
				c.disc(q+Vector2(14,-3),1.3,"ffffff")
				for s in [-1,1]:c.draw_line(q+Vector2(s*5,12),q+Vector2(s*5,18),Color("5a4a58"),3.,true)
				if m.ok:c.write(str(i+1),q+Vector2(0,-20),17)

func vessel(kind):
	match kind:
		"tierra":soil()
		"hilo":
			c.draw_arc(Vector2(0,8),46.,.35,PI-.35,40,Color("5a3168"),4.,true)
			for i in roundi(c.progress*6.):
				var a=PI-.55-i*.41
				c.blob(Vector2(0,8)+Vector2.from_angle(a)*46.,8.5,["ff6f86","ffd257","6fd0ff","8fd86f","c9a9ec","ff9d5c"][i])
		"robot":robot(roundi(c.progress*5.),Vector2(0,36),1.)
		"barrilete":
			kite(Vector2(0,10),46.)
			for i in roundi(c.progress*3.):prop("moñito",Vector2(6*sin(i*2.),64+i*13),.7)
		"castillo":
			c.disc(Vector2(0,78),86.,"efd196",.3)
			for i in [-1,1]:
				c.plank(Rect2(Vector2(i*46-17,-10),Vector2(34,84)),"e3bd78",4)
				c.draw_colored_polygon(PackedVector2Array([Vector2(i*46-22,-10),Vector2(i*46+22,-10),Vector2(i*46,-46)]),Color("ff9fbe"))
			c.plank(Rect2(-34,16,68,60),"efcf90",4)
			c.disc(Vector2(0,64),13.,"b98f52",1.3)
			for i in roundi(c.progress*4.):prop(["cuenta","cuenta","moñito","moñito"][i],[Vector2(-20,30),Vector2(20,30),Vector2(-46,-48),Vector2(46,-48)][i],.9)
		"canasto","baul":
			if kind=="baul":
				c.plank(Rect2(-60,-2,120,22),"c98354",9)
				c.plank(Rect2(-56,16,112,62),"ff9fbe",9)
				c.plank(Rect2(-9,18,18,18),"ffd257",4)
				for s in [-1,1]:c.plank(Rect2(s*38-5,16,10,62),"fff0d6",2,false)
			else:prop("canasto",Vector2(0,44),1.7)
		"estante":
			for j in 2:c.plank(Rect2(-74,4+j*44,148,9),"c98354",3)
			for i in 6:c.plank(Rect2(-64+i*13,-30,11,34),["ff9fbe","8fd3b6","ffd257","b39cf5"][i%4],2)
			for i in roundi(c.progress*3.):c.plank(Rect2(18+i*14,-30,12,34),["7fc4ff","ff9d6b","8fd3b6"][i],2)
		"pileta":
			c.disc(Vector2(0,40),70.,"5a3168",.6)
			c.disc(Vector2(0,38),67.,"c7cfdf",.6)
			c.disc(Vector2(0,40),56.,"8fd6f7",.56)
			prop("plato_sucio",Vector2(0,40),1.1)
			if c.progress>0.:bubbles(Vector2(0,38),14,48.)
		"lavarropas":prop("lavarropas",Vector2(0,30),1.35)
		"bañera":
			c.plank(Rect2(-86,10,172,66),"ffffff",26)
			c.disc(Vector2(0,20),78.,"8fd6f7",.2)
			bubbles(Vector2(0,20),12,62.)
			for i in roundi(c.progress*3.):prop(["pato","barco","pelota"][i],Vector2(-42+i*42,12+2.*sin(c.clock*3.+i)),.8)
		"soga":
			c.draw_line(Vector2(-90,4),Vector2(90,4),Color("dba06b"),4.,true)
			for s in [-1,1]:c.plank(Rect2(s*88-5,-10,10,90),"c98354",3)
			for i in roundi(c.progress*3.):prop([c.garment(),"media","media"][i],Vector2([0,-50,50][i],34),1.)
		_:return false
	return true

func prop(k,p,s=1.):
	match k:
		"pato":
			c.blob(p+Vector2(0,6)*s,16.*s,"ffd94f",.75)
			c.blob(p+Vector2(9,-8)*s,10.*s,"ffd94f")
			c.disc(p+Vector2(19,-6)*s,5.*s,"ff8f45",.6)
			c.disc(p+Vector2(12,-11)*s,1.8*s,"3a2433")
		"barco":
			c.plank(Rect2(p+Vector2(-20,4)*s,Vector2(40,14)*s),"ff8f7a",6)
			c.draw_line(p+Vector2(0,4)*s,p+Vector2(0,-22)*s,Color("5a3168"),3.,true)
			c.draw_colored_polygon(PackedVector2Array([p+Vector2(2,-22)*s,p+Vector2(18,0)*s,p+Vector2(2,0)*s]),Color("8fd3ff"))
		"pelota":
			c.blob(p,17.*s,"ff8f7a")
			c.disc(p,17.*s,"fff0c0",.3)
			c.disc(p,6.*s,"ffd257")
		"bloque":
			c.plank(Rect2(p-Vector2(15,15)*s,Vector2(30,30)*s),"8fd3b6",5)
			c.star(p,9.*s,"ffffff")
		"cuenta":
			c.blob(p,12.*s,"ff8fb7")
			c.disc(p,4.*s,"5a3168")
		"cabeza":
			c.draw_line(p+Vector2(0,-14)*s,p+Vector2(0,-26)*s,Color("5a3168"),3.,true)
			c.blob(p+Vector2(0,-27)*s,4.*s,"ff6f86")
			c.plank(Rect2(p+Vector2(-21,-16)*s,Vector2(42,32)*s),"fff6de",8)
			for i in [-1,1]:
				c.disc(p+Vector2(i*9,-2)*s,5.*s,"6fd0ff")
				c.disc(p+Vector2(i*9,-2)*s,2.2*s,"3a2433")
			c.draw_arc(p+Vector2(0,5)*s,5.*s,.2,PI-.2,12,Color("3a2433"),2.,true)
		"brazo":
			c.plank(Rect2(p+Vector2(-6,-16)*s,Vector2(12,32)*s),"ffd257",5)
			c.blob(p+Vector2(0,17)*s,8.*s,"ff9d5c")
		"rueda":
			c.blob(p,12.*s,"5a3f8c")
			c.disc(p,5.*s,"ffd257")
		"robot":robot(5,p+Vector2(0,8)*s,s)
		"moñito":
			for i in [-1,1]:c.draw_colored_polygon(PackedVector2Array([p,p+Vector2(i*17,-9)*s,p+Vector2(i*17,9)*s]),Color("ff5f86"))
			c.blob(p,5.*s,"ffb0c8")
		"semilla":c.blob(p,8.*s,"e9b36f",1.4)
		"maiz":
			c.blob(p,13.*s,"ffcf3f",1.15)
			c.disc(p+Vector2(-3,-4)*s,4.*s,"fff0a8")
		"pochoclo":for i in 3:popcorn(p+Vector2((i-1)*13,-abs(i-1)*-6)*s,12.*s)
		"balde":
			c.draw_colored_polygon(PackedVector2Array([p+Vector2(-26,-20)*s,p+Vector2(26,-20)*s,p+Vector2(19,30)*s,p+Vector2(-19,30)*s]),Color("e8506a"))
			for i in [-1,1]:c.draw_colored_polygon(PackedVector2Array([p+Vector2(i*12-4,-20)*s,p+Vector2(i*12+4,-20)*s,p+Vector2(i*9+3,30)*s,p+Vector2(i*9-3,30)*s]),Color("fff6e2"))
			for i in 5:popcorn(p+Vector2(-20+i*10,-23)*s,8.*s)
		"libro":
			c.plank(Rect2(p-Vector2(13,18)*s,Vector2(26,36)*s),"7fc4ff",3)
			c.plank(Rect2(p-Vector2(7,11)*s,Vector2(14,8)*s),"ffffff",2,false)
		"media":
			c.plank(Rect2(p+Vector2(-8,-20)*s,Vector2(15,30)*s),"b39cf5",5)
			c.plank(Rect2(p+Vector2(-8,4)*s,Vector2(26,14)*s),"b39cf5",6)
			c.plank(Rect2(p+Vector2(-8,-20)*s,Vector2(15,8)*s),"ffffff",3)
		"pasta":
			c.plank(Rect2(p+Vector2(-11,-24)*s,Vector2(22,40)*s),"ffffff",5)
			c.plank(Rect2(p+Vector2(-9,-14)*s,Vector2(18,14)*s),"6fd6c4",2,false)
			c.plank(Rect2(p+Vector2(-6,16)*s,Vector2(12,9)*s),"ff8f7a",2)
		"cepillo":
			c.plank(Rect2(p+Vector2(-40,2)*s,Vector2(80,11)*s),"7fc4ff",5)
			c.plank(Rect2(p+Vector2(-38,-9)*s,Vector2(28,12)*s),"ffffff",3)
			if c.progress>0.:c.blob(p+Vector2(-24,-14)*s,9.*s,"6fd6c4",.5)
		"vaso_agua":
			c.plank(Rect2(p+Vector2(-13,-20)*s,Vector2(26,42)*s),"d9f5ff",5)
			c.plank(Rect2(p+Vector2(-10,-6)*s,Vector2(20,25)*s),"7fd2ff",4,false)
		"boca":
			c.blob(p,34.*s,"ff9aa8",.7)
			c.disc(p,26.*s,"8c3550",.62)
			c.plank(Rect2(p+Vector2(-18,-13)*s,Vector2(36,11)*s),"ffffff",4,false)
		"flor":flower(p,12.*s)
		"mora_chica":face(p,28.*s)
		"plato_sucio":
			c.blob(p,34.*s,"ffffff",.6)
			for i in 5:c.disc(p+Vector2.from_angle(i*1.3)*Vector2(16,8)*s,5.*s,"b98048",.7)
		"escurridor":
			c.plank(Rect2(p+Vector2(-34,8)*s,Vector2(68,14)*s),"8fb7d6",4)
			for i in 6:c.draw_line(p+Vector2(-28+i*11,10)*s,p+Vector2(-28+i*11,-24)*s,Color("8fb7d6"),4.*s,true)
		"canasto":
			c.plank(Rect2(p+Vector2(-34,-18)*s,Vector2(68,42)*s),"e9b36f",9)
			for i in 3:c.draw_line(p+Vector2(-30,-6+i*10)*s,p+Vector2(30,-6+i*10)*s,Color("c98354"),2.6,true)
			c.plank(Rect2(p+Vector2(-37,-22)*s,Vector2(74,9)*s),"c98354",4)
		"lavarropas":
			c.plank(Rect2(p+Vector2(-38,-46)*s,Vector2(76,88)*s),"ffffff",10)
			for i in 3:c.disc(p+Vector2(-24+i*12,-34)*s,4.*s,["ff9fbe","ffd257","8fd3b6"][i])
			c.blob(p+Vector2(0,4)*s,27.*s,"9fb7d8")
			c.disc(p+Vector2(0,4)*s,21.*s,"7fd2ff")
			for i in 3:
				var a=c.turn+c.clock*(3. if c.progress>0. else .4)+i*TAU/3.
				c.disc(p+Vector2(0,4)*s+Vector2.from_angle(a)*11.*s,7.*s,["ff9fbe","ffd257","ffffff"][i])
		"placard":
			c.plank(Rect2(p+Vector2(-34,-46)*s,Vector2(68,90)*s),"b98cc8",8)
			c.plank(Rect2(p+Vector2(-28,-40)*s,Vector2(56,76)*s),"5a3a68",4,false)
			for i in 4:c.plank(Rect2(p+Vector2(-24+i*13,-32)*s,Vector2(10,36)*s),["ff9fbe","8fd3b6","ffd257","7fc4ff"][i],3)
		"canilla":
			c.plank(Rect2(p+Vector2(-6,-34)*s,Vector2(12,40)*s),"c7cfdf",4)
			c.plank(Rect2(p+Vector2(-6,-36)*s,Vector2(38,11)*s),"c7cfdf",5)
			for i in 5:
				if c.progress>i*.2:c.draw_line(p+Vector2(22+i*2,-22+fposmod(c.clock*80+i*9,40))*s,p+Vector2(22+i*2,-14+fposmod(c.clock*80+i*9,40))*s,Color("7fd2ff"),3.,true)
		_:return false
	return true

# Cosas que se cierran y se abren deslizando: cortina, manta, puerta del lavarropas.
func curtain():
	var u=c.progress if c.info.abre else 1.-c.progress
	match c.info.con:
		"cortina":
			c.plank(Rect2(-84,-78,168,160),"fff4dc",10)
			c.plank(Rect2(-74,-68,148,140),Color("8fd3ff").lerp(Color("4a4a86"),u),4,false)
			c.disc(Vector2(38,-34),16.,Color("ffe27a").lerp(Color("fff0c0"),u))
			c.disc(Vector2(-20,66),60.,Color("7fc48a").lerp(Color("4c7a68"),u),.35)
			var h=lerpf(18.,140.,u)
			c.plank(Rect2(-76,-70,152,h),"ff9fbe",5)
			for i in 6:c.draw_line(Vector2(-62+i*25,-66),Vector2(-62+i*25,-74+h),Color("ffc6d8"),4.,true)
			c.disc(Vector2(0,-70+h),7.,"ffd257")
		"manta":
			c.plank(Rect2(-80,-80,160,164),"fff4dc",14)
			c.plank(Rect2(-52,-70,104,46),"ffffff",14)
			face(Vector2(0,-38),28.)
			var h=lerpf(100.,34.,u)
			c.plank(Rect2(-76,80-h,152,h),"b39cf5",10)
			c.plank(Rect2(-76,80-h,152,14),"fff0d6",6,false)
			for i in 4:c.star(Vector2(-54+i*36,96-h+14),7.,"ffe27a") if h>40 else null
		"lavarropas":
			prop("lavarropas",Vector2(0,0),1.6)
			c.draw_set_transform(c.center+Vector2(-43*(u),6)*c.unit,0.,Vector2(c.unit*maxf(.12,1.-u),c.unit))
			c.draw_arc(Vector2.ZERO,40.,0,TAU,40,Color("5a3168"),9.,true)
			c.draw_arc(Vector2.ZERO,40.,0,TAU,40,Color("ffd257"),5.,true)
			c.base()

func hint(u):
	match c.info.g:
		"porciones":
			for m in c.marks:
				if not m.ok:return m.p
		"tocar":
			for m in c.marks:
				if not m.ok:return m.p
		"pesas":return Vector2(0,40.*cos(u*TAU))
		"pasos":return Vector2(44 if u<.5 else -44,18)
		"seguir":return target()
		"doblar":return Vector2(lerpf(-50,50,u),0)
	return Vector2.ZERO
