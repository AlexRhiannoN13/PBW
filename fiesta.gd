extends "res://tarjeta.gd"
# Fiesta en el jardín: vienen los amigos, se soplan las velitas, se rompe la piñata y se baila.
const CENTRO=Vector3(-13.6,0,8.1)
var centro=CENTRO
var lista=[]
var adorno
var velas=[]
var golpes=0
var fase=0
var fin=0.
var golpe=0.
var de_quien=""
func setup(game):g=game
func foco():return CENTRO+Vector3(0,.3,0)
# En ronda detrás de la mesa, dejando libre el lado de la cámara.
func lugar(i):
	var a=PI*.42+PI*1.16*(i+.5)/maxi(1,lista.size())
	return CENTRO+Vector3(sin(a)*3.1,.055,cos(a)*2.4)
func empezar():
	if g.gente.fiesta!=null:return
	g.close_panel()
	lista=g.gente.amigos_desde(1).filter(func(k):return not (k=="Nina" and g.vecinos.activa))
	if lista.is_empty():
		g.say("Primero, ¡a hacer amigos!")
		return
	lista.sort_custom(func(a,b):return g.gente.puntos.get(a,0)>g.gente.puntos.get(b,0))
	de_quien=g.gente.cumple()
	if de_quien in lista:lista.erase(de_quien);lista.push_front(de_quien)
	lista=lista.slice(0,7)
	decorar()
	g.gente.fiesta=self
	for i in lista.size():
		var k=lista[i]
		var a=g.gente.todos[k]
		g.gente.soltar(a)
		a.plan=[]
		a.path=[]
		a.pide=null
		a.estado="fiesta"
		# Los que están lejos ya entraron al jardín.
		if a.n.position.distance_to(CENTRO)>16.:a.n.position=Vector3(-6.+(i%2)*1.2,.055,6.+floori(i/2.)*1.2)
	g.house.upper=false
	g.mora.position=CENTRO+Vector3(-1.9,.055,1.3)
	g.mora.path.clear()
	g.mora.pose("",0)
	g.mora.rotation.y=.9
	fase=0
	golpes=0
	velas=[true,true,true,true,true]
	fin=0.
	g.sound.play("timbre")
	open_card("¡Fiesta!")
	g.radius=17.5
	g.pitch=.62
	g.yaw=-.42
func decorar():
	if adorno:adorno.free()
	var o=g.house
	adorno=o.node(g.world.outdoor,CENTRO.x,0,CENTRO.z)
	g.musica.drum(adorno,0,.4,0,1.7,.8,"ff9fbe")
	g.musica.drum(adorno,0,.83,0,1.9,.08,"fff6de")
	g.musica.drum(adorno,0,1.02,0,.95,.3,"ffd98c")
	g.musica.drum(adorno,0,1.27,0,.7,.22,"ffb0c8")
	for i in 5:
		o.b(adorno,.2*cos(i*TAU/5.),1.47,.2*sin(i*TAU/5.),.05,.2,.05,o.accent[i])
	for i in 6:
		for j in 2:
			var x=(-1 if j else 1)*3.9
			o.e(adorno,x+.3*sin(i*2.),2.+.3*cos(i*3.),-1.6+i*.62,.5,.6,.5,o.accent[i%5])
	for i in 15:
		var u=i/14.
		o.b(adorno,-3.9+7.8*u,3.3-1.1*sin(PI*u),-2.4,.3,.3,.04,o.accent[i%5]).rotation.z=PI/4
	for s in [-1,1]:o.b(adorno,s*3.9,1.7,-2.4,.1,3.4,.1,"fff6de")
	# Pasto y paredes no se tocan: es un adorno, se saca entero al terminar.
func closed():
	g.gente.fiesta=null
	if adorno:adorno.queue_free();adorno=null
	g.autofocus()
func vela(i):return Vector2(48+i*16,30)
func toca(p,_id):
	if fase==0:
		for i in 5:
			if velas[i] and vela(i).distance_to(p)<9.:
				velas[i]=false
				g.sound.play("clic")
				burst(vela(i),6,["ffffff","e6d3ea"])
		if not velas.has(true):avanzar()
	elif fase==1:
		if p.distance_to(Vector2(80+16*sin(clock*2.4),42))<24.:
			golpes+=1
			golpe=1.
			g.sound.play("madera")
			burst(p,10)
			if golpes>=7:avanzar()
	else:
		burst(p,14)
		g.sound.note("xilo",pow(2.,[0,2,4,7,9,12][randi()%6]/12.))
		g.mora.pose("Bailar",1.2)
func avanzar():
	fase+=1
	g.sound.play("timbre")
	for i in 6:burst(Vector2(randf()*160,randf()*70),10)
	if fase==2:
		fin=12.
		g.vida.state.stock.append_array(["Caramelo","Chocolate","Caramelo"])
		g.mora.pose("Bailar",12.)
func late(dt):
	golpe=maxf(0.,golpe-dt*4.)
	if fase<2:return
	fin-=dt
	if fmod(fin,.5)<dt:burst(Vector2(randf()*160,randf()*30),8)
	if fin<=0.:
		for k in lista:g.gente.sumar(k,5 if k==de_quien else 3)
		g.world.fun=1.
		leave()
		g.say("¡Qué linda fiesta!")
func pinta():
	rect(0,0,160,99,"ffe9f3",6)
	for i in 12:poly([Vector2(4+i*13,2),Vector2(14+i*13,2),Vector2(9+i*13,12)],["ff8fb7","ffd257","8fd3b6","9fb8ff"][i%4])
	match fase:
		0:
			rect(32,40,96,26,"ffb0c8",4,true)
			rect(24,62,112,28,"ffd98c",4,true)
			for i in 8:dot(Vector2(31+i*14,64),6,"fff6de",.7)
			for i in 5:
				rect(vela(i).x-2,33,4,12,["8fd3b6","ffd257","9fb8ff","ff8fb7","c9a9ec"][i],1,true)
				if velas[i]:
					dot(vela(i)+Vector2(.6*sin(clock*9.+i),-1),4,"ffbe4d",1.4)
					dot(vela(i),2,"fff6c8",1.4)
			var left=velas.find(true)
			if left>=0:icon("Dedo",vela(left)+Vector2(5,9+2*sin(clock*6.)),15)
		1:
			var p=Vector2(80+16*sin(clock*2.4),42)
			line(Vector2(80,8),p+Vector2(0,-16),"8a4f36",1.4)
			star(p,24+3*golpe,"5a3168")
			star(p,22+3*golpe,["ff8fb7","ffd257","8fd3b6"][golpes%3])
			dot(p,10,"ffd257")
			for s in [-1,1]:dot(p+Vector2(s*3.4,-1),1.4,"3a2433")
			draw_arc(at(p+Vector2(0,2)),4*unit,.2,PI-.2,14,Color("9e414c"),1.2*unit,true)
			for i in 7:dot(Vector2(56+i*8,88),2.6,"ffbe4d" if i<golpes else "e6d3ea")
		2:
			for i in lista.size():
				var x=80+(i-(lista.size()-1)*.5)*20
				cara(lista[i],Vector2(x,52-6*absf(sin(clock*6.+i))),8.5)
			for s in [-1,1]:icon("Música",Vector2(80+s*62,30+3*sin(clock*5.)*s),15)
func cara(k,p,r):
	var look=g.gente.todos[k].row[5]
	dot(p+Vector2(0,r*1.25),r*.95,look.color,.62)
	dot(p+Vector2(0,-r*.16),r*1.08,look.hair)
	dot(p+Vector2(0,r*.08),r*.93,look.skin)
	for i in 5:dot(p+Vector2((i-2)*r*.36,-r*(.62-.05*absf(i-2.))),r*.33,look.hair)
	poly([p+Vector2(-r*.5,-r*.9),p+Vector2(r*.5,-r*.9),p+Vector2(0,-r*2.)],"ffd257")
	for s in [-1,1]:draw_arc(at(p+Vector2(s*r*.36,r*.16)),r*.17*unit,PI,TAU,10,Color("462544"),r*.1*unit,true)
	draw_arc(at(p+Vector2(0,r*.32)),r*.34*unit,.25,PI-.25,14,Color("9e414c"),r*.1*unit,true)
