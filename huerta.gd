extends RefCounted
# Invernadero: cuatro canteros. Plantar, regar, cuidar y cosechar para la cocina.
# Las plantas siguen creciendo aunque el juego esté cerrado.
const LUGAR=Vector3(27.,0.,7.6)
const CULTIVOS={"Frutilla":"ef385a","Tomate":"fa5131","Manzana":"e64948","Pera":"add53c"}
enum {VACIO,SECO,BROTE,BICHOS,CRECE,LISTO}
const TIEMPO=40.
var g
var c
var plots=[]
var beds=[]
var current=0
func setup(game):
	g=game
	c=g.city
	for i in 4:plots.append({"k":"","e":VACIO,"t":0.})
	var h=g.home
	var n=c.node(h,LUGAR.x,0,LUGAR.z)
	# Lo alto se desvanece si tapa a Mora; el piso y los zócalos quedan siempre.
	n.set_meta("oclusion","unidad")
	var base=c.node(h,LUGAR.x,0,LUGAR.z)
	for i in 13:c.b(base,0,.02,-2.34+i*.39,4.7,.04,.38,["e9c9a0","dcb98e"][i%2])
	var glass=h.paint("c9f2ee66",.12)
	glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	for s in [-1,1]:
		g.world.solid(LUGAR.x+s*2.36,LUGAR.z,.14,5.1)
		c.b(base,s*2.36,.32,0,.14,.64,5.1,"f6b7a4")
		c.b(n,s*2.36,1.4,0,.04,1.6,5.,"c9f2ee").material_override=glass
		c.b(n,s*2.36,2.2,0,.14,.1,5.1,"fff6de")
		for i in 6:c.b(n,s*2.36,1.4,-2.5+i,.12,1.6,.1,"fff6de")
		var slope=c.node(n,s*1.2,2.72,0)
		slope.rotation.z=-s*.42
		c.b(slope,0,0,0,2.62,.03,5.1,"c9f2ee").material_override=glass
		for i in 6:c.b(slope,0,.02,-2.5+i,2.64,.07,.09,"fff6de")
		# Frente con entrada en el medio.
		g.world.solid(LUGAR.x+s*1.66,LUGAR.z+2.55,1.4,.14)
		c.b(base,s*1.66,.32,2.55,1.4,.64,.14,"f6b7a4")
		c.b(n,s*1.66,1.4,2.55,1.36,1.6,.04,"c9f2ee").material_override=glass
		c.b(n,s*.94,1.1,2.55,.13,2.2,.15,"fff6de")
	g.world.solid(LUGAR.x,LUGAR.z-2.55,4.7,.14)
	c.b(base,0,.32,-2.55,4.7,.64,.14,"f6b7a4")
	c.b(n,0,1.4,-2.55,4.7,1.6,.04,"c9f2ee").material_override=glass
	c.b(n,0,3.23,0,.16,.12,5.2,"fff6de")
	c.b(n,0,2.2,2.55,4.7,.1,.15,"fff6de")
	for i in 7:c.e(n,-1.2+i*.4,2.28+.05*cos(i*2.),2.64,.24,.2,.12,["ff8fb7","ffd257","8fd07a"][i%3])
	for i in 4:
		var x=(1 if i%2 else -1)*1.52
		var z=-1.35 if i<2 else 1.1
		var k="Cantero %d"%(i+1)
		var bed=h.group(k,LUGAR+Vector3(x,0,z),1.24,1.7)
		c.sections[k]=LUGAR+Vector3(signf(x)*.32,.055,z)
		c.b(bed,0,.27,0,1.24,.54,1.7,"c98354")
		for s in [-1,1]:c.b(bed,0,.5,s*.84,1.32,.1,.12,"e3a56d")
		for s in [-1,1]:c.b(bed,s*.6,.5,0,.12,.1,1.7,"e3a56d")
		var soil=c.b(bed,0,.53,0,1.08,.06,1.54,"7a5138")
		var grown=c.node(bed,0,.56,0)
		var mark=c.node(bed,0,1.75,0)
		beds.append([bed,soil,grown,mark,-1])
	redraw_all()

func redraw_all():
	for i in 4:draw(i)
func draw(i):
	var b=beds[i]
	var p=plots[i]
	for q in b[2].get_children()+b[3].get_children():q.free()
	b[1].material_override=g.home.paint("5f3d2c" if p.e in [BROTE,CRECE,LISTO] else "8f6446")
	b[4]=stage(p)
	if p.k!="":
		var big=[0.,.12,.4,.62,.86,1.][p.e]
		if p.e in [BROTE,CRECE]:big+=.2*(1.-p.t/TIEMPO)
		for j in 4:
			var plant=c.node(b[2],.26*(1 if j%2 else -1),0,.42*(1 if j>1 else -1))
			plant.scale=Vector3.ONE*maxf(.18,big)
			plant.rotation.y=j*1.3
			if p.k in ["Manzana","Pera"]:
				c.b(plant,0,.3,0,.08,.6,.08,"9a6a48")
				for a in 3:c.e(plant,.13*cos(a*2.1),.72,.13*sin(a*2.1),.46,.42,.46,"6fbf72" if a else "8fd07a")
			else:
				for a in 5:
					var leaf=c.e(plant,.17*cos(a*1.26),.2,.17*sin(a*1.26),.3,.1,.2,"6fbf72" if a%2 else "8fd07a")
					leaf.rotation=Vector3(0,-a*1.26,.5)
				if p.k=="Tomate":c.b(plant,0,.34,0,.05,.68,.05,"e3c08a")
			if p.e==LISTO:
				for a in 3:c.e(plant,.23*cos(a*2.1+.6),.55 if p.k!="Frutilla" else .16,.23*sin(a*2.1+.6),.18,.19,.18,CULTIVOS[p.k])
	# Un cartelito muestra qué necesita.
	match p.e:
		SECO:
			c.e(b[3],0,-.02,0,.26,.26,.2,"5fbdf5")
			c.e(b[3],0,.14,0,.13,.24,.12,"5fbdf5")
		BICHOS:
			c.e(b[3],0,0,0,.34,.26,.24,"ff6f6f")
			for s in [-1,1]:c.e(b[3],s*.07,.03,.1,.08,.08,.08,"3a2433")
		LISTO:g.house.star(b[3],Vector3.ZERO,.12)

# Cuánto creció, en saltos: se redibuja sólo cuando cambia.
func stage(p):return p.e*10+int(5.*p.t/TIEMPO)

func use(k):
	if not k.begins_with("Cantero"):return false
	current=int(k.right(1))-1
	var p=plots[current]
	g.mora.rotation.y=PI*.5*signf(beds[current][0].global_position.x-g.mora.position.x)
	match p.e:
		VACIO:choose()
		SECO:g.chef.play("Regar",func():next(BROTE))
		BICHOS:g.chef.play("Cuidar la planta",func():next(CRECE))
		LISTO:g.chef.play("Cosechar",harvest)
		_:g.say("%s · falta un ratito"%p.k)
	return true

func choose():
	g.vida.panel("¿Qué plantamos?")
	var r=g.vida.row(1)
	for k in CULTIVOS:g.vida.card(r,k,plant.bind(k))
	g.vida.btn(g.vida.row(3),"Cerrar",g.vida.close)

func plant(k):
	g.vida.close()
	var i=current
	g.chef.play("Plantar",func():
		plots[i]={"k":k,"e":SECO,"t":0.}
		draw(i)
		g.save()
		g.say("¡Ahora agua!"))

func next(e):
	plots[current].e=e
	plots[current].t=TIEMPO
	draw(current)
	g.world.fun=minf(1.,g.world.fun+.2)
	g.save()
	g.say("¡A crecer!")

func harvest():
	var k=plots[current].k
	for i in 3:g.vida.state.stock.append(k)
	plots[current]={"k":"","e":VACIO,"t":0.}
	draw(current)
	g.save()
	g.say("¡3 de %s para la cocina!"%k)

func grow(dt):
	for i in 4:
		var p=plots[i]
		if p.e not in [BROTE,CRECE]:continue
		p.t=maxf(0.,p.t-dt)
		if p.t<=0.:p.e=BICHOS if p.e==BROTE else LISTO
		if stage(p)!=beds[i][4]:draw(i)

func tick(dt):
	grow(dt*(1.4 if g.rain else 1.))
	if g.mora.position.distance_squared_to(LUGAR)>400.:return
	for b in beds:
		b[3].position.y=1.7+.07*sin(g.time*3.)
		b[3].rotation.y=g.time

func save():return {"canteros":plots,"cuando":Time.get_unix_time_from_system()}
func restore(d):
	for i in 4:plots[i]={"k":"","e":VACIO,"t":0.}
	if d is Dictionary and d.get("canteros") is Array:
		for i in mini(4,d.canteros.size()):
			var p=d.canteros[i]
			if not p is Dictionary or p.get("k","") not in CULTIVOS:continue
			var e=p.get("e",0)
			var t=p.get("t",0.)
			if not (e is float or e is int) or not (t is float or t is int) or not is_finite(t) or not is_finite(e):continue
			e=clampi(int(e),SECO,LISTO)
			plots[i]={"k":p.k,"e":e,"t":clampf(t,0.,TIEMPO)}
		var when=d.get("cuando",0.)
		if when is float and is_finite(when):grow(clampf(Time.get_unix_time_from_system()-when,0.,TIEMPO))
	redraw_all()
