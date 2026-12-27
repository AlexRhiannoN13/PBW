extends "res://tarjeta.gd"
# Telescopio: unir las estrellas en orden descubre un dibujo en el cielo.
const FIGURAS={
	"Corazón":[[80,78],[52,52],[50,34],[64,26],[80,38],[96,26],[110,34],[108,52]],
	"Cohete":[[80,14],[94,34],[94,62],[108,78],[80,70],[52,78],[66,62],[66,34]],
	"Pez":[[36,30],[56,48],[80,30],[108,34],[126,48],[108,62],[80,66],[56,48],[36,66]],
	"Perrita":[[62,22],[98,22],[122,40],[116,64],[102,48],[94,74],[66,74],[58,48],[44,64],[38,40]],
	"Casita":[[80,14],[116,42],[106,42],[106,78],[54,78],[54,42],[44,42]]}
var figure=""
var linked=0
var reveal=0.
var found=[]
func setup(game):g=game
func use(k):
	if k!="Telescopio":return false
	g.house.last_room=g.house.goals.Telescopio
	g.house.activity="Estrellas del cielo"
	g.mora.pose("",0)
	g.mora.rotation.y=PI*.82
	g.look_at_mora(6.6)
	g.sight.keep=g.house.stations.Telescopio
	virtual()
	return true

func virtual():
	next()
	open_card("Unir las estrellas")

func next():
	var left=FIGURAS.keys().filter(func(k):return k not in found and k!=figure)
	if left.is_empty():left=FIGURAS.keys().filter(func(k):return k!=figure)
	figure=left[randi()%left.size()]
	linked=0
	reveal=0.

func point(i):
	var p=FIGURAS[figure][i%FIGURAS[figure].size()]
	return Vector2(p[0],p[1])
func toca(p,_id):link(p)
func arrastra(p,_id):link(p)
func link(p):
	if reveal>0.:return
	if linked<=FIGURAS[figure].size() and point(linked).distance_to(p)<12.:
		burst(point(linked),7,["fff6c8","ffd257"])
		g.sound.note("xilo",pow(2.,[0,2,4,5,7,9,11,12,14,16][mini(linked,9)]/12.))
		linked+=1
		if linked>FIGURAS[figure].size():
			reveal=.01
			if figure not in found:found.append(figure)
			g.world.fun=1.
			for j in 6:burst(Vector2(randf_range(20,140),randf_range(10,80)),8)
			g.save()

func late(dt):
	g.mora.head.rotation.x=-.32
	if reveal>0.:
		reveal+=dt
		if reveal>3.6:next()

func closed():
	if g.house.activity=="Estrellas del cielo":g.house.end_action()
	g.autofocus()

func pinta():
	rect(-2,0,164,90,"1d1a4a",6)
	for i in 40:dot(Vector2(fmod(i*37.,158)+1,fmod(i*23.,86)+2),.3+.25*absf(sin(clock*2.+i)),"ffffff")
	var n=FIGURAS[figure].size()
	if reveal>0.:
		var pts=PackedVector2Array()
		for i in n:pts.append(at(point(i)))
		var color=Color({"Corazón":"ff6f96","Cohete":"8fd8ff","Pez":"ffb04d","Perrita":"ffb34c","Casita":"ff9fbe"}[figure],minf(.8,reveal))
		if not Geometry2D.triangulate_polygon(pts).is_empty():draw_colored_polygon(pts,color)
		if figure in ["Perrita","Corazón"]:
			for s in [-1,1]:dot(Vector2(80+s*12,50),2.6,"3a2433")
			draw_arc(at(Vector2(80,55)),6*unit,.3,PI-.3,14,Color("3a2433"),1.4*unit,true)
		if figure=="Cohete":ring(Vector2(80,44),7,"fff6c8")
		if figure=="Pez":dot(Vector2(112,45),2.4,"3a2433")
		if figure=="Casita":rect(74,58,12,20,"8a4f36",2)
	for i in linked-1:line(point(i),point(i+1),"fff6c8",1.3)
	for i in n:
		var on=i<linked
		var here=i==linked%n and reveal<=0.
		star(point(i),4.+(1.6*sin(clock*6.)+1. if here else 0.),"ffd257" if on or here else "b8b4e6")
	for i in FIGURAS.size():star(Vector2(60+i*10,95.5),3.2,"ffbe4d" if FIGURAS.keys()[i] in found else "e6d7f7")

func save():return found
func restore(d):
	found.clear()
	if d is Array:
		for k in d:
			if k in FIGURAS and k not in found:found.append(k)
