extends "res://tarjeta.gd"
# Huellitas: conocer a cada animal, cuidarlo, encariñarse, ponerle nombre y adoptarlo.
const BICHOS={
	"cat":{"color":"c96a30","oreja":"99451f","tipo":"perro","cuento":["Casa","Dormir","Pelota"],"come":"Galleta"},
	"friend":{"color":"e3ac6b","oreja":"8c5a47","tipo":"gato","cuento":["Lluvia","Casa","Manos"],"come":"Leche"},
	"Perro":{"color":"c98354","oreja":"8a4f36","tipo":"perro","cuento":["Plaza","Pelota","Casa"],"come":"Galleta"},
	"Conejo":{"color":"fff0e6","oreja":"ffb0c8","tipo":"conejo","cuento":["Flor","Jardín","Casa"],"come":"Manzana"},
	"Loro":{"color":"62bd87","oreja":"52adc9","tipo":"loro","cuento":["Música","Casa","Charlar"],"come":"Banana"},
	"Tortuga":{"color":"a2d853","oreja":"94724c","tipo":"tortuga","cuento":["Pileta","Dormir","Flor"],"come":"Frutilla"}}
const NOMBRES=["Coco","Canela","Copito","Nube","Manchas","Kiwi","Pipa","Lulú","Rayo","Miel","Pancho","Uva"]
var modo="lista"
var quien=""
var carino={}
var cuenta=0
var bicho=Vector2(80,48)
var meta=Vector2(80,48)
var latido=0.
var feliz=0.
var mano=Vector2(-99,0)
var pagina=0
# La tienda: todo lo que se elige queda puesto en el animal, en la ficha y en el mundo.
const COSAS=[["cuello","Collar rosa","ff6fae"],["cuello","Collar turquesa","4fc4bd"],["cuello","Pañuelo","ff8a5c"],["cuello","Collar de flores","b98ae0"],["cabeza","Moño","ff5f8f"],["cabeza","Gorrito","6fa8ff"],["cabeza","Corona","ffd257"],["boca","Hueso","fff6e6"],["boca","Pelota","ff7a94"]]
var puesto={}
var vestidos={}
func cosa(i):return Rect2(62+(i%3)*33,2+floori(i/3.)*27,30,25)
func lugar_de(i):return COSAS[i][0]
func llevar(i):
	var now=puesto.get(quien,{})
	var where=lugar_de(i)
	if now.get(where,-1)==i:now.erase(where)
	else:now[where]=i
	puesto[quien]=now
	vestir(quien)
	feliz=1.5
	g.world.fun=1.
	g.sound.play("timbre")
	burst(Vector2(28,40),16,[COSAS[i][2],"ffd257"])
	g.save()
# Puntos de apoyo en el modelo 3D: cuello, ancho del cuello, copete y boca.
const APOYO={"cat":[Vector3(0,.0,.045),.3,Vector3(0,.29,.03),Vector3(0,.02,.27)],"friend":[Vector3(0,.37,.13),.22,Vector3(0,.65,.18),Vector3(0,.42,.42)],"Perro":[Vector3(0,.46,.2),.3,Vector3(0,.79,.28),Vector3(0,.5,.62)],"Conejo":[Vector3(0,.47,.16),.42,Vector3(0,.9,.24),Vector3(0,.5,.58)],"Loro":[Vector3(0,.42,.22),.3,Vector3(0,.74,.32),Vector3(0,.42,.62)],"Tortuga":[Vector3(0,.16,.22),.26,Vector3(0,.38,.34),Vector3(0,.14,.56)]}
func vestir(id):
	for n in vestidos.get(id,[]):n.free()
	vestidos[id]=[]
	var body=cuerpo(id)
	if body==null:return
	var c=g.city
	var at=APOYO[id]
	# El collar de siempre se saca cuando se prueba otro.
	if id=="cat":body.get_node("Titere").piezas.Collar.visible=not puesto.get(id,{}).has("cuello")
	for where in puesto.get(id,{}):
		var i=int(puesto[id][where])
		var tint=COSAS[i][2]
		var parent=body
		if id=="cat":
			parent=body.get_node("Titere/Cuello" if where=="cuello" else "Titere/Frente")
		var n=c.node(parent,0,0,0)
		vestidos[id].append(n)
		n.position=at[{"cuello":0,"cabeza":2,"boca":3}[where]]
		var w=at[1]
		match i:
			0,1:
				c.e(n,0,0,0,w*1.12,.075,w*1.05,tint)
				c.e(n,0,-.05,w*.52,.08,.09,.04,"ffd257")
			2:
				c.e(n,0,0,0,w*1.12,.08,w*1.05,tint)
				c.e(n,0,-.09,w*.5,w*.62,.2,.05,tint)
				for j in 3:c.e(n,(j-1)*w*.17,-.08,w*.5+.03,.04,.04,.02,"fff6de")
			3:for j in 9:c.e(n,cos(j*TAU/9.)*w*.52,0,sin(j*TAU/9.)*w*.5,.11,.1,.11,["ff8fcb","ffd257","b98ae0"][j%3])
			4:
				for s in [-1,1]:c.e(n,s*.09,.03,0,.16,.13,.07,tint).rotation.z=s*.4
				c.e(n,0,.03,.02,.07,.07,.07,"fff0a8")
			5:
				c.e(n,0,.02,0,.26,.16,.26,tint)
				c.e(n,0,.0,.13,.2,.035,.18,tint)
				c.e(n,0,.11,0,.06,.06,.06,"fff6de")
			6:
				c.e(n,0,.02,0,.24,.07,.24,tint)
				for j in 5:c.e(n,cos(j*TAU/5.)*.1,.09,sin(j*TAU/5.)*.1,.05,.13,.05,tint)
				for j in 5:c.e(n,cos(j*TAU/5.)*.1,.16,sin(j*TAU/5.)*.1,.045,.045,.045,"ff6f86")
			7:
				c.b(n,0,0,0,.24,.05,.05,tint)
				for s in [-1,1]:for t in [-1,1]:c.e(n,s*.13,t*.03,0,.08,.075,.07,tint)
			8:
				c.e(n,0,0,.03,.17,.17,.17,tint)
				c.e(n,0,0,.03,.178,.06,.178,"fff1cd")
# Lo mismo, dibujado en la lámina.
func adorno(i,p,r):
	var tint=COSAS[i][2]
	match i:
		0,1,3:
			for j in 11:
				var a=lerpf(.5,PI-.5,j/10.)
				dot(p+Vector2(cos(a)*r*.95,sin(a)*r*.5),r*(.2 if i==3 else .15),tint if i!=3 else ["ff8fcb","ffd257","b98ae0"][j%3])
			if i<3:dot(p+Vector2(0,r*.68),r*.2,"ffd257")
		2:
			poly([p+Vector2(-r*.95,0),p+Vector2(r*.95,0),p+Vector2(0,r*.95)],tint)
			for j in 3:dot(p+Vector2((j-1)*r*.4,r*.25),r*.1,"fff6de")
		4:
			for s in [-1,1]:poly([p,p+Vector2(s*r*.8,-r*.45),p+Vector2(s*r*.8,r*.45)],tint)
			dot(p,r*.24,"fff0a8")
		5:
			dot(p+Vector2(0,-r*.1),r*.6,tint)
			dot(p+Vector2(r*.2,r*.25),r*.7,tint,.28)
			dot(p+Vector2(0,-r*.7),r*.17,"fff6de")
		6:
			poly([p+Vector2(-r*.7,r*.35),p+Vector2(-r*.8,-r*.5),p+Vector2(-r*.35,-r*.05),p+Vector2(0,-r*.7),p+Vector2(r*.35,-r*.05),p+Vector2(r*.8,-r*.5),p+Vector2(r*.7,r*.35)],tint)
			for j in 3:dot(p+Vector2((j-1)*r*.4,r*.15),r*.12,"ff6f86")
		7:
			line(p+Vector2(-r*.5,0),p+Vector2(r*.5,0),"f3e2c4",r*.34)
			for s in [-1,1]:for t in [-1,1]:dot(p+Vector2(s*r*.6,t*r*.2),r*.26,"f3e2c4")
		8:
			dot(p,r*.6,tint)
			line(p+Vector2(-r*.55,0),p+Vector2(r*.55,0),"fff1cd",r*.22)
func adornos(id,p,r):
	for where in puesto.get(id,{}):
		adorno(int(puesto[id][where]),p+{"cuello":Vector2(0,r*.62),"cabeza":Vector2(0,-r*.95),"boca":Vector2(r*.1,r*.75)}[where],r*{"cuello":.62,"cabeza":.42,"boca":.42}[where])
func setup(game):g=game
func datos():return g.vida.afternoon.d
func nombre(id):return datos()[id]
func en_casa(id):
	if id=="cat":return true
	return g.vida.state.pet if id=="friend" else datos()["has"+id]
func abrir(id=""):
	modo="lista" if id=="" else "ficha"
	quien=id
	feliz=1.
	open_card("Huellitas" if id=="" else nombre(id))
	g.mora.path.clear()
	g.radius=9.
func use(k):
	if k not in ["Ada","Veterinaria","Coco","Veterinaria-1","Veterinaria1"]:return false
	if k=="Coco":abrir("friend")
	elif k in ["Veterinaria-1","Veterinaria1"]:abrir()
	else:g.turno.pedir(g.gente.filas.vete,abrir)
	return true
# El animal elegido está de verdad al lado de Mora y reacciona a lo que se le hace.
func cuerpo(id):
	if id=="cat":return g.luma
	return g.city.kitten if id=="friend" else g.vida.games.pets.get(id)
func al_lado():
	var m=g.mora.position
	for s in [1,-1]:
		var p=m+Vector3(cos(g.yaw),0,-sin(g.yaw))*s*.95+Vector3(sin(g.yaw),0,cos(g.yaw))*.2
		if g.gente.libre(p):return p
	return m+Vector3(sin(g.yaw),0,cos(g.yaw))*.95
func presente():
	for id in BICHOS:
		if id!=quien and id!="cat" and not en_casa(id) and id!="friend":cuerpo(id).hide()
	if quien=="" or modo=="lista":return
	var n=cuerpo(quien)
	var p=al_lado()
	n.show()
	n.position=Vector3(p.x,(.4 if quien=="Loro" else .055)+.22*absf(sin(clock*7.))*minf(1.,feliz),p.z)
	n.rotation=Vector3(0,g.yaw+.25*sin(clock*2.),0)
func foco():
	if quien=="" or modo=="lista":return null
	return (g.mora.position+cuerpo(quien).position)*.5
func closed():
	g.turno.soltar()
	if not g.vida.state.pet:
		g.city.kitten.position=Vector3(21,0,35)
		g.city.kitten.rotation=Vector3.ZERO
	g.autofocus()
func casilla(i):return Rect2(2+(i%3)*53,2+floori(i/3.)*49,50,46)
func boton(i):return Rect2(62+(i%2)*49,31+floori(i/2.)*26.5,46,25)
func chapita(i):return Rect2(2+(i%4)*39.5,8+floori(i/4.)*25,37,22)
func atras():return Rect2(2,84,40,15)
func toca(p,_id):
	if modo!="lista" and atras().has_point(p):
		modo="lista" if modo=="ficha" else "ficha"
		if modo=="lista":title="Huellitas"
		return
	match modo:
		"lista":
			for i in BICHOS.size():
				if casilla(i).has_point(p):
					quien=BICHOS.keys()[i]
					modo="ficha"
					title=nombre(quien)
					feliz=1.
					g.sound.play({"gato":"gato","perro":"guau"}.get(BICHOS[quien].tipo,"clic"))
					return
		"ficha":
			for i in 4:
				if boton(i).has_point(p):accion(i);return
			if Rect2(100,84,58,15).has_point(p):
				modo="tienda"
				g.sound.play("clic")
				return
			if Rect2(0,0,56,80).has_point(p):
				feliz=1.
				burst(p,8,["ff5f86","ffb0c8"])
				g.sound.play({"gato":"gato","perro":"guau"}.get(BICHOS[quien].tipo,"clic"))
		"revisar":
			if Vector2(80,46).distance_to(p)<30.:
				# Se escucha el corazón: cada latido que se acompaña suma.
				if fmod(latido,1.)>.72 or fmod(latido,1.)<.3:
					cuenta+=1
					feliz=1.
					burst(Vector2(80,56),8,["ff5f86","ffb0c8"])
					g.sound.play("clic")
					if cuenta>=5:cuidado()
		"jugar":
			if p.y<80:
				meta=Vector2(clampf(p.x,16,144),clampf(p.y,26,66))
				g.sound.play("madera")
		"comer":mano=p
		"tienda":
			for i in COSAS.size():
				if cosa(i).has_point(p):llevar(i);return
			if Rect2(0,0,56,80).has_point(p):
				feliz=1.
				burst(p,8,["ff5f86","ffb0c8"])
		"nombre":
			for i in NOMBRES.size():
				if chapita(i).has_point(p):
					datos()[quien]=NOMBRES[i]
					title=NOMBRES[i]
					burst(p,16)
					g.sound.play("timbre")
					g.save()
					modo="ficha"
					return
func arrastra(p,_id):
	if modo=="comer":mano=p
func suelta(p,_id):
	if modo!="comer":return
	if p.distance_to(Vector2(80,50))<30. or p.distance_to(Vector2(24,60))<16.:
		cuenta+=1
		feliz=1.
		burst(Vector2(80,56),9,["ffd257","ff9fbe"])
		g.sound.play("comer")
		if cuenta>=4:cuidado()
	mano=Vector2(-99,0)
func accion(i):
	cuenta=0
	g.sound.play("clic")
	bicho=Vector2(40,50)
	meta=Vector2(110,50)
	latido=0.
	mano=Vector2(-99,0)
	if i<3:modo=["revisar","jugar","comer"][i]
	elif en_casa(quien) or carino.get(quien,0)<3:
		if en_casa(quien) or carino.get(quien,0)>0:modo="nombre"
	else:adoptar()
func cuidado():
	carino[quien]=mini(9,carino.get(quien,0)+1)
	g.world.fun=1.
	g.sound.play("timbre")
	burst(Vector2(80,40),24,["ff5f86","ffb0c8","ffd257"])
	modo="ficha"
	feliz=1.4
	g.save()
func adoptar():
	if quien=="friend":g.vida.state.pet=true
	else:
		datos()["has"+quien]=true
		g.vida.games.pets[quien].position=g.mora.position+Vector3.RIGHT
	carino[quien]=maxi(4,carino.get(quien,0))
	modo="nombre"
	for i in 6:burst(Vector2(randf()*160,randf()*60),10)
	g.sound.play("timbre")
	g.say("¡"+nombre(quien)+" viene a casa!")
	g.save()
func late(dt):
	feliz=maxf(0.,feliz-dt*.7)
	presente()
	if modo=="revisar":latido+=dt*.9
	if modo=="jugar":
		bicho=bicho.move_toward(meta,dt*70.)
		if bicho.distance_to(meta)<2. and meta!=Vector2(-1,-1) and cuenta<5:
			cuenta+=1
			feliz=1.
			burst(meta,8)
			g.sound.play({"gato":"gato","perro":"guau"}.get(BICHOS[quien].tipo,"clic"))
			meta=Vector2(randf_range(20,140),randf_range(30,64))
			if cuenta>=5:cuidado()
func corazones(p,r):
	for i in 3:corazon(p+Vector2((i-1)*r*2.7,0),r,"ff5f86" if carino.get(quien,0)>i else "e6d3ea")
func corazon(p,r,c):
	for s in [-1,1]:dot(p+Vector2(s*r*.5,-r*.25),r*.58,c)
	poly([p+Vector2(-r*1.02,0),p+Vector2(r*1.02,0),p+Vector2(0,r*1.15)],c)
func animal(id,p,r,mood=0.):
	dibujo(id,p,r,mood)
	adornos(id,p+Vector2(0,-1.2*r*.1*maxf(0.,mood)),r)
func dibujo(id,p,r,mood=0.):
	var b=BICHOS[id]
	var kind=b.tipo
	p.y-=r*.12*absf(sin(clock*7.))*minf(1.,mood)
	match kind:
		"gato":for s in [-1,1]:poly([p+Vector2(s*r*.25,-r*.7),p+Vector2(s*r*.95,-r*.55),p+Vector2(s*r*.82,-r*1.35)],b.oreja)
		"perro":for s in [-1,1]:dot(p+Vector2(s*r*.95,-r*.05),r*.42,b.oreja,1.7)
		"conejo":
			for s in [-1,1]:
				dot(p+Vector2(s*r*.42,-r*1.35),r*.3,b.color,2.4)
				dot(p+Vector2(s*r*.42,-r*1.3),r*.15,b.oreja,3.)
		"loro":for i in 3:poly([p+Vector2((i-1)*r*.2-r*.12,-r*.8),p+Vector2((i-1)*r*.2+r*.12,-r*.8),p+Vector2((i-1)*r*.42,-r*1.5)],["ff6f86","ffd257","52adc9"][i])
		"tortuga":
			dot(p+Vector2(0,r*.75),r*1.35,b.oreja,.62)
			for i in 3:dot(p+Vector2((i-1)*r*.72,r*.72),r*.24,"b98f62")
	dot(p,r,b.color,.92)
	if id=="cat":
		dot(p+Vector2(0,-r*.35),r*.17,"fffaf2",3.)
	if kind in ["gato","perro"]:dot(p+Vector2(0,r*.38),r*.5,"fff6e6",.75)
	for s in [-1,1]:
		if mood>.4:draw_arc(at(p+Vector2(s*r*.4,0)),r*.17*unit,PI,TAU,10,Color("3a2433"),r*.1*unit,true)
		else:
			dot(p+Vector2(s*r*.4,-r*.08),r*.15,"3a2433")
			dot(p+Vector2(s*r*.36,-r*.14),r*.05,"ffffff")
		dot(p+Vector2(s*r*.66,r*.25),r*.15,Color("ff7f8e77"),.7)
	if kind=="loro":poly([p+Vector2(-r*.24,r*.1),p+Vector2(r*.24,r*.1),p+Vector2(0,r*.55)],"ffac4f")
	else:
		dot(p+Vector2(0,r*.2),r*.12,"8a3f57")
		draw_arc(at(p+Vector2(0,r*.34)),r*(.2+.08*mood)*unit,.2,PI-.2,12,Color("8a3f57"),r*.08*unit,true)
func volver_boton():
	rect(2,84,40,15,"e3d3ff",6,true)
	line(Vector2(14,91.5),Vector2(30,91.5),"5a3168",2.2)
	for s in [-1,1]:line(Vector2(14,91.5),Vector2(19,91.5+s*4),"5a3168",2.2)
func pinta():
	match modo:
		"lista":
			for i in BICHOS.size():
				var id=BICHOS.keys()[i]
				var r=casilla(i)
				rect(r.position.x,r.position.y,r.size.x,r.size.y,["ffe9c8","dff1ff","ffe3d3","ffe3ee","d9f4cf","eef7c8"][i],6,true)
				animal(id,r.get_center()+Vector2(0,-4 if BICHOS[id].tipo=="tortuga" else (2 if BICHOS[id].tipo=="conejo" else -1)),11.,.5 if carino.get(id,0)>0 else 0.)
				text(nombre(id),Vector2(r.get_center().x,r.end.y-6),6.4)
				if en_casa(id):icon("Casa",r.position+Vector2(43,8),12)
				elif carino.get(id,0)>0:
					for j in 3:corazon(r.position+Vector2(6+j*6,7),2.3,"ff5f86" if carino[id]>j else "e6d3ea")
		"ficha":
			rect(0,0,56,80,"f3e8ff",6)
			animal(quien,Vector2(28,38),17.,feliz)
			corazones(Vector2(28,69),4.4)
			# Su historia, contada con dibujos.
			for i in 3:
				rect(62+i*33,2,29,28,"fff6de",5)
				icon(BICHOS[quien].cuento[i],Vector2(76.5+i*33,16),18)
				if i<2:poly([Vector2(91.5+i*33,12),Vector2(91.5+i*33,20),Vector2(94.5+i*33,16)],"cbb8d8")
			var ready_now=carino.get(quien,0)>=3 and not en_casa(quien)
			for i in 4:
				var r=boton(i)
				rect(r.position.x,r.position.y,r.size.x,r.size.y,["ffc9d9","b6f0c2","ffe08a","ffd257" if ready_now else "e3d3ff"][i],7,true)
				var c=r.get_center()
				if i==0:corazon(c+Vector2(0,-4+sin(clock*6.)),7,"ff5f86")
				elif i==1:icon("Pelota",c+Vector2(0,-4),15)
				elif i==2:icon(BICHOS[quien].come,c+Vector2(0,-4),15)
				else:icon("Casa" if ready_now else "Pintar",c+Vector2(0,-4),15)
				text(["Revisar","Jugar","Comer","Adoptar" if ready_now else "Nombre"][i],c+Vector2(0,8.5),5.6)
			volver_boton()
			rect(100,84,58,15,"ffc6e4",6,true)
			adorno(4,Vector2(112,91.5),6.)
			text("Tienda",Vector2(134,91.5),6.4)
		"tienda":
			rect(0,0,56,80,"fdeaf5",6)
			animal(quien,Vector2(28,42),17.,feliz)
			for i in COSAS.size():
				var r=cosa(i)
				var on=int(puesto.get(quien,{}).get(lugar_de(i),-1))==i
				rect(r.position.x,r.position.y,r.size.x,r.size.y,"fff0a8" if on else ["fff6de","eaf6ff","f3e8ff"][floori(i/3.)],6,true)
				adorno(i,r.get_center()+Vector2(0,-1.5 if i in [0,1,2,3] else 0.),8.5)
				if on:corazon(r.position+Vector2(26,4),2.6,"ff5f86")
			volver_boton()
		"revisar":
			rect(0,0,160,81,"e6fbf4",6)
			animal(quien,Vector2(80,40),24.,feliz)
			var u=fmod(latido,1.)
			var on=u>.72 or u<.3
			var r=7.+4.*exp(-u*6.)
			corazon(Vector2(80,68),r,"ff5f86")
			draw_arc(at(Vector2(80,68)),(10+24*(1.-u))*unit,0,TAU,40,Color("ffbe4d") if on else Color("ffffff"),2*unit,true)
			draw_arc(at(Vector2(104,50)),18*unit,.4,2.6,20,Color("5a6f8c"),2*unit,true)
			icon("Dedo",Vector2(92,74+2*sin(clock*6.)),17)
			for i in 5:dot(Vector2(66+i*8,92),2.6,"ff5f86" if i<cuenta else "e6d3ea")
			volver_boton()
		"jugar":
			rect(0,0,160,81,"bfeaff",6)
			rect(0,50,160,31,"9be08a",5)
			dot(meta+Vector2(0,8),6,Color(0,0,0,.12),.4)
			icon("Pelota",meta,14)
			animal(quien,bicho,14.,feliz)
			for i in 5:dot(Vector2(66+i*8,92),2.6,"ffbe4d" if i<cuenta else "e6d3ea")
			volver_boton()
		"comer":
			rect(0,0,160,81,"fff1df",6)
			animal(quien,Vector2(80,40),23.,feliz)
			dot(Vector2(80,72),18,"6fd0ff",.35)
			rect(8,44,32,32,"ffffff",6,true)
			icon(BICHOS[quien].come,Vector2(24,60),20)
			if mano.x>0:icon(BICHOS[quien].come,mano,22)
			else:
				var u=fmod(clock,1.8)/1.8
				icon("Dedo",Vector2(26,64).lerp(Vector2(76,52),smoothstep(.2,.9,u))+Vector2(4,6),17)
			for i in 4:dot(Vector2(68+i*8,92),2.6,"ffbe4d" if i<cuenta else "e6d3ea")
			volver_boton()
		"nombre":
			for i in NOMBRES.size():
				var r=chapita(i)
				rect(r.position.x,r.position.y,r.size.x,r.size.y,["ffd0ea","b6f0c2","ffe08a","c9ecff"][i%4],8,true)
				text(NOMBRES[i],r.get_center(),7)
			volver_boton()
func save():
	var d=carino.duplicate()
	d["puesto"]=puesto.duplicate(true)
	return d
func restore(d):
	carino.clear()
	puesto.clear()
	if d is Dictionary and d.get("puesto") is Dictionary:
		for id in d.puesto:
			if not BICHOS.has(id) or not d.puesto[id] is Dictionary:continue
			puesto[id]={}
			for where in d.puesto[id]:
				var v=d.puesto[id][where]
				if (v is float or v is int) and is_finite(v) and int(v)>=0 and int(v)<COSAS.size() and COSAS[int(v)][0]==where:puesto[id][where]=int(v)
	for id in BICHOS:vestir(id)
	if d is Dictionary:
		for k in d:
			if BICHOS.has(k) and (d[k] is float or d[k] is int) and is_finite(d[k]):carino[k]=clampi(int(d[k]),0,9)
