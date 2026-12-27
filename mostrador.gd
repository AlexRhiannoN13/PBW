extends "res://tarjeta.gd"
# Heladería y café: Mora arma lo suyo, se sienta con quien esté y se lo come a mordiscos.
const HELADOS=["fff4dd","ca8851","945338","f2e0c4","88503c","cd9858","ba784a"]
const TOQUES=["Frutilla","Chocolate","Galleta","Estrellas"]
const BEBIDAS=[["Chocolatada","8c5a3c"],["Leche","fff8ee"],["Jugo","ffae42"],["Té","d98a4e"]]
const RICURAS=["Medialuna","Galleta","Alfajor","Pan"]
var local=""
var fase="armar"
var bolas=[]
var toques=[]
var vaso=0
var bebida=-1
var lleno=0.
var sirviendo=false
var plato=[]
var mordidas=0
var silla
var boca=0.
func setup(game):g=game
func abrir(k):
	local=k
	fase="armar"
	bolas=[]
	toques=[]
	vaso=0
	bebida=-1
	lleno=0.
	sirviendo=false
	plato=[]
	mordidas=0
	silla=null
	open_card(k)
	g.mora.path.clear()
	g.mora.rotation.y=PI*.5
	g.yaw=-.9
	g.pitch=.4
	g.radius=8.
func closed():
	g.turno.soltar()
	g.sight.keep=null
	if silla:
		silla.de=null
		silla=null
		g.mora.position=g.city.sections[local]+Vector3(0,.055,0)
		g.mora.pose("",0)
	g.autofocus()
func foco():return silla.mira+Vector3(0,.3,0) if silla else null
func gusto(i):return Rect2(2+(i%4)*20,4+floori(i/4.)*22,18.5,20)
func toque(i):return Rect2(2+i*20,50,18.5,18)
func dulce(i):return Rect2(2+i*20,58,18.5,20)
func taza(i):return Rect2(2+i*20,4,18.5,24)
func listo():return bolas.size()>0 if local=="Heladería" else (lleno>.6 or plato.size()>0)
func toca(p,_id):
	if fase=="comer":
		mordidas+=1
		boca=1.
		g.sound.play("comer")
		burst(Vector2(80,40),10,["fff4dd","ffb0c8","ca8851"])
		if mordidas>=6:terminar()
		return
	if Rect2(88,80,34,18).has_point(p) and listo():sentarse();return
	if Rect2(125,80,34,18).has_point(p) and listo():para_llevar();return
	if local=="Heladería":
		for i in 7:
			if gusto(i).has_point(p):
				if bolas.size()<3:
					bolas.append(i)
					burst(Vector2(122,40-bolas.size()*8),8,[HELADOS[i]])
					g.sound.play("clic")
				else:bolas=[];toques=[]
				return
		for i in 4:
			if toque(i).has_point(p) and bolas.size():
				if i in toques:toques.erase(i)
				else:toques.append(i)
				g.sound.play("clic")
				return
		for i in 2:
			if Rect2(2+i*40,74,38,24).has_point(p):vaso=i;g.sound.play("clic")
	else:
		for i in 4:
			if taza(i).has_point(p):
				if bebida!=i:lleno=0.
				bebida=i
				g.sound.play("clic")
				return
			if dulce(i).has_point(p):
				if plato.size()<3:plato.append(RICURAS[i])
				else:plato=[]
				g.sound.play("clic")
				return
		if Rect2(2,32,78,22).has_point(p) and bebida>=0:sirviendo=true
func suelta(_p,_id):sirviendo=false
func gustos():return g.world.flavors
func para_llevar():
	var bag=g.vida.state.bag
	if local=="Heladería":bag.append(gustos()[bolas[0]])
	else:
		for s in plato:bag.append(s)
		if plato.is_empty():bag.append("Leche")
	leave()
	g.say("¡Está en tu mochila!")
func sentarse():
	g.turno.soltar()
	var kind="helado" if local=="Heladería" else "cafe"
	var free=g.gente.sitios[kind].filter(func(s):return s.de==null)
	fase="comer"
	mordidas=0
	if free.is_empty():return
	# Si hay alguien sentado, Mora se sienta en su mesa.
	silla=free[0]
	for s in free:
		if g.gente.sitios[kind].any(func(o):return o.de!=null and o.mira==s.mira):silla=s
	silla.de={"n":g.mora,"k":"Mora"}
	g.mora.pose("Sentarse",999.)
	g.mora.position=silla.p+Vector3(0,.46,0)
	var d=silla.mira-silla.p
	g.mora.rotation.y=atan2(d.x,d.z)
	g.yaw=-.5
	g.radius=9.
	# La mesa donde se come queda siempre a la vista.
	for k in g.home.items:
		if k.begins_with(local) and g.home.items[k].global_position.distance_to(silla.mira)<1.:g.sight.keep=g.home.items[k]
	var mate=companía()
	if mate!="":
		g.gente.sumar(mate,3)
		g.gente.globo(g.gente.todos[mate],"Saludar",3.)
func companía():
	if silla==null:return ""
	for s in g.gente.sitios["helado" if local=="Heladería" else "cafe"]:
		if s!=silla and s.de!=null and s.mira==silla.mira and s.de.k in g.gente.PERSONAS:return s.de.k
	return ""
func terminar():
	g.world.food=1.
	g.world.fun=minf(1.,g.world.fun+.35)
	g.sound.play("timbre")
	leave()
	g.say("¡Qué rico!")
func late(dt):
	boca=maxf(0.,boca-dt*3.)
	if sirviendo:lleno=minf(1.,lleno+dt*.55)
	if fase=="comer":
		g.mora.limbs[1].rotation=Vector3(-1.2-1.*boca,0,-.3)
		if silla:for i in 2:g.mora.limbs[2+i].rotation.x=-1.35
func helado(p,s,left=1.):
	if vaso==0:
		poly([p+Vector2(-11,0)*s,p+Vector2(11,0)*s,p+Vector2(0,34)*s],"e8ac5c")
		for i in 3:line(p+Vector2(-8+i*5,1)*s,p+Vector2(-2+i*2.4,24-i*4)*s,"c98343",.9)
	else:
		poly([p+Vector2(-14,0)*s,p+Vector2(14,0)*s,p+Vector2(9,20)*s,p+Vector2(-9,20)*s],"ff9fbe")
		rect(p.x-15*s,p.y-2*s,30*s,4*s,"ffd0e2",1.5)
	var count=ceili(bolas.size()*left)
	for i in count:
		var q=p+Vector2(0,-5-i*11)*s
		dot(q,12.4*s,"5a3168")
		dot(q,11.6*s,HELADOS[bolas[i]])
		dot(q+Vector2(-4,-4)*s,3*s,Color(1,1,1,.45))
	if count==0:return
	var top=p+Vector2(0,-5-(count-1)*11)*s
	for k in toques:
		match k:
			0:icon("Frutilla",top+Vector2(0,-12)*s,12*s)
			1:
				for j in 4:dot(top+Vector2(-9+j*6,-3+(j%2)*3)*s,3.4*s,"6b3b2b")
			2:icon("Galleta",top+Vector2(10,-7)*s,11*s)
			3:
				for j in 9:dot(top+Vector2(sin(j*2.4)*9,-3+cos(j*1.7)*6)*s,1.2*s,["ff6f86","8fd86f","6fd0ff","ffd257"][j%4])
func bandeja(p,left=1.):
	if bebida>=0:
		rect(p.x-30,p.y-14,24,28,"ffffff",3,true)
		var h=24*lleno*left
		if h>1.:rect(p.x-28,p.y+12-h,20,h,BEBIDAS[bebida][1],2)
		draw_arc(at(p+Vector2(-5,0)),6*unit,-1.3,1.3,16,Color("5a3168"),2*unit,true)
		if lleno>.5:for i in 2:draw_arc(at(p+Vector2(-22+i*8,-20-2*sin(clock*3.+i))),3*unit,-1.,2.,10,Color("ffffffcc"),1.2*unit,true)
	dot(p+Vector2(22,10),19,"5a3168",.4)
	dot(p+Vector2(22,9.5),18,"ffffff",.4)
	for i in ceili(plato.size()*left):icon(plato[i],p+Vector2(12+i*10,2-(i%2)*4),16)
func pinta():
	if fase=="comer":
		rect(0,0,160,80,"ffe9f3" if local=="Heladería" else "ffeeda",6)
		var left=1.-mordidas/6.
		if local=="Heladería":helado(Vector2(80,40+2*sin(clock*3.)),1.25,left)
		else:bandeja(Vector2(80,40),left)
		var mate=companía()
		if mate!="":g.amigos.cara_en(self,mate,Vector2(134,36+1.5*sin(clock*5.)),13.)
		icon("Dedo",Vector2(98,56+2*sin(clock*6.)),18)
		for i in 6:dot(Vector2(60+i*8,90),2.6,"ffbe4d" if i<mordidas else "e6d3ea")
		return
	rect(84,2,76,74,"fff0f6" if local=="Heladería" else "fff1df",6)
	if local=="Heladería":
		for i in 7:
			var r=gusto(i)
			rect(r.position.x,r.position.y,r.size.x,r.size.y,"dfe7ef",4,true)
			dot(r.get_center()+Vector2(0,1),7.6,HELADOS[i],.8)
			dot(r.get_center()+Vector2(-2,-2),2.6,Color(1,1,1,.5))
		for i in 4:
			var r=toque(i)
			rect(r.position.x,r.position.y,r.size.x,r.size.y,"ffe08a" if i in toques else "ffffff",4,true)
			icon(TOQUES[i],r.get_center(),13)
		for i in 2:
			rect(2+i*40,74,38,24,"ffd0ea" if vaso==i else "f3ecf8",6,vaso==i)
			var p=Vector2(21+i*40,81)
			if i==0:poly([p+Vector2(-6,0),p+Vector2(6,0),p+Vector2(0,14)],"e8ac5c")
			else:poly([p+Vector2(-7,1),p+Vector2(7,1),p+Vector2(5,12),p+Vector2(-5,12)],"ff9fbe")
		helado(Vector2(122,42),1.)
	else:
		for i in 4:
			var r=taza(i)
			rect(r.position.x,r.position.y,r.size.x,r.size.y,"ffe08a" if bebida==i else "ffffff",4,true)
			rect(r.position.x+4,r.position.y+6,10.5,12,BEBIDAS[i][1],2,true)
			r=dulce(i)
			rect(r.position.x,r.position.y,r.size.x,r.size.y,"ffffff",4,true)
			icon(RICURAS[i],r.get_center(),15)
		rect(2,32,78,22,"b6f0c2" if bebida>=0 else "efe6f5",7,bebida>=0)
		icon("Cafetera",Vector2(18,43),17)
		rect(32,40,42,6,"ffffff",3)
		if lleno>.03:rect(32,40,maxf(6,42*lleno),6,BEBIDAS[maxi(0,bebida)][1],3,true)
		if bebida>=0 and lleno<.6 and not sirviendo:icon("Dedo",Vector2(56,50+2*sin(clock*6.)),15)
		bandeja(Vector2(118,40))
	var ready_now=listo()
	rect(88,80,34,18,"ffd257" if ready_now else "efe6f5",6,ready_now)
	icon("Sentarse",Vector2(105,89),14)
	rect(125,80,34,18,"c9ecff" if ready_now else "efe6f5",6,ready_now)
	icon("Mochila",Vector2(142,89),14)
