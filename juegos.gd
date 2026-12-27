extends RefCounted
var v
var g
var shots=[]
var pedals
var previous=Vector3.ZERO
var turn=0.
var track
var lane=1
var runner=0.
var obstacle=1
var rounds=0

var car
var rock
var pets={}
func setup(owner):
	v=owner
	g=v.g
	var c=v.c
	var desk=c.prop("Compu",8.2,-7.6,1.88,1.)
	c.b(desk,0,.87,0,1.88,.1,1.04,"efb883")
	for s in [-1,1]:c.b(desk,.81*s,.42,0,.11,.86,.92,"bc785f")
	c.b(desk,0,1.51,-.26,1.38,.97,.13,"514468")
	c.b(desk,0,1.51,-.18,1.24,.83,.05,"80d6e3")
	for i in 3:c.b(desk,-.4+i*.38,1.55,-.14,.28,.28,.05,c.TONOS[i])
	c.b(desk,0,.95,.21,1.,.07,.34,"fff2ce")
	for i in 9:c.b(desk,-.41+i*.1,1,.21,.08,.044,.22,"937797")
	c.e(desk,.36,.98,.31,.21,.12,.31,"f599b4")
	for i in 2:
		var key=["Fútbol","Básquet"][i]
		var x=-26.+i*5
		var n=c.prop(key,x,4.24,3.6 if not i else 1.,.4)
		c.sections[key]=Vector3(x,0,10)
		c.b(n,0,.015,3.57,4.8,.025,7.7,["68b58c","d58566"][i])
		for s in [-1,1]:c.b(n,s*2.27,.04,3.57,.04,.03,7.42,"fff9ec")
		c.b(n,0,.04,5.01,4.52,.03,.05,"fff9ec")
		if i:
			c.b(n,0,1.37,0,.13,2.72,.13,"4c5770")
			c.b(n,0,2.56,0,1.68,1.17,.12,"fff5df")
			c.b(n,0,2.16,.12,.5,.12,.3,"d94d46")
			for j in 16:
				var a=TAU*j/16.
				c.b(n,.46*cos(a),2.15,.65+.46*sin(a),.21,.07,.07,"f14e54").rotation.y=-a+PI/2
				c.b(n,.41*cos(a),1.93,.65+.41*sin(a),.025,.44,.025,"fffdf2")
		else:
			for s in [-1,1]:c.b(n,s*1.7,1.,0,.11,2,.11,"fffbee")
			c.b(n,0,2,0,3.51,.11,.11,"fffbee")
			for j in 15:c.b(n,-1.68+j*.24,1.,-.14,.025,2,.025,"f4f6e3")
			for j in 9:c.b(n,0,.22*j,-.14,3.4,.025,.025,"f4f6e3")
		var q=c.node(n,0,.34,4.92)
		c.e(q,0,0,0,.58,.58,.58,"ef943c" if i else "fffced")
		for j in 3:c.e(q,0,0,0,.59,.08,.59,"663855").rotation.z=j*PI/3
		shots.append([q,0.,false])
	var bike=c.bikes[0]
	c.e(bike,0,.92,-.27,.39,.12,.49,"834757")
	c.b(bike,0,.87,.79,.58,.29,.36,"e7ac67")
	for i in 4:c.b(bike,0,.77+i*.07,.79,.61,.025,.39,"ffdd97")
	c.e(bike,.23,1.22,.53,.13,.12,.13,"ffc148")
	c.e(bike,0,.82,.99,.19,.18,.08,"fff7bc")
	for wheel in c.wheels.slice(0,2):
		for j in 6:c.b(wheel,0,0,0,.247,.5,.022,"9d939e").rotation.x=j*PI/6
	pedals=c.node(bike,0,.34,.03)
	for s in [-1,1]:
		c.b(pedals,.14*s,.1*s,0,.06,.24,.05,"665264")
		c.b(pedals,.21*s,.21*s,0,.2,.05,.16,"f8c352")
	for species in ["Loro","Tortuga"]:
		var a=c.node(g.city,16,.2,35)
		pets[species]=a
		var bird=species=="Loro"
		c.e(a,0,.23,0,.45,.64 if bird else .33,.6,"62bd87")
		c.e(a,0,.54 if bird else .19,.32,.38,.38,.37,"a2d853")
		for s in [-1,1]:
			c.e(a,s*.11,.59 if bird else .23,.46,.055,.066,.057,"342c42")
			c.e(a,s*.23,.26 if bird else .08,0,.15,.36 if bird else .13,.48,"52adc9" if bird else "739e53")
		if bird:c.e(a,0,.46,.54,.17,.23,.19,"ffac4f")
		else:c.e(a,0,.29,-.04,.52,.36,.55,"94724c")
		a.hide()
	for a in [g.luma,g.mora]:a.rebuild()
func pet_menu():
	v.panel("Amigos del barrio")
	for i in 4:
		var id=["cat","friend","Loro","Tortuga"][i]
		var r=v.row(i)
		var name=v.afternoon.d[id]
		v.btn(r,["Gatita","Gatito","Loro","Tortuga"][i]+"   •   "+name,rename.bind(id))
		if i>1:v.btn(r,"Adoptar" if not v.afternoon.d["has"+id] else "Llamar",adopt.bind(id),"b6efd7")
	v.btn(v.row(4),"Cerrar",v.close)
func adopt(id):
	v.afternoon.d["has"+id]=true
	pets[id].position=g.mora.position+Vector3.RIGHT
	v.close()
func rename(id):
	v.panel("Elegí un nombre")
	var edit=LineEdit.new()
	edit.text=v.afternoon.d[id]
	edit.max_length=16
	edit.custom_minimum_size=Vector2(410,75)
	edit.add_theme_font_size_override("font_size",30)
	v.row(1).add_child(edit)
	v.btn(v.row(2),"Guardar",func():
		if edit.text.strip_edges()!="":v.afternoon.d[id]=edit.text.strip_edges()
		g.save()
		pet_menu())
	v.btn(v.row(3),"Volver",pet_menu)
	edit.grab_focus()
	edit.select_all()
func desktop():
	v.panel("Mi compu")
	var r=v.row(0)
	v.btn(r,"Pintar",app.bind("Pintar"),"ffb6ce")
	v.btn(r,"Galería",app.bind("Galería"),"ade3fb")
	v.btn(v.row(1),"Recetas y compras",v.afternoon.book,"ffe7ab")
	v.btn(v.row(2),"Jugar",console,"aff1d5")
	v.btn(v.row(4),"Apagar",v.close)
func app(k):
	v.close()
	g.draw_panel()
	if k=="Galería":g.studio.command("Galería")
func console():
	v.panel("Tarde de juegos")
	var r=v.row(0)
	v.btn(r,"Parejas",memory,"aff0dc")
	v.btn(r,"Autitos",race,"ffcf8e")
	# Los mismos fichines del playroom, también en la compu y la consola.
	r=v.row(1)
	for k in ["Estrellas","Topos","Ladrillos","Pinball"]:v.btn(r,k,g.salon.open.bind(k),"d9ccff")
	v.btn(v.row(4),"Salir",v.close)
func memory():
	v.close()
	g.rooms.play_memory()
func race():
	v.panel("Autitos   •   Esquivá los conos")
	track=ColorRect.new()
	track.color=Color("44395b")
	track.size=Vector2(501,285)
	track.position=(g.hud.size-track.size)*.5-Vector2(0,51)
	g.sheet.add_child(track)
	for x in [166,333]:
		for i in 7:rect(x,i*44,4,24,"ffecc4")
	car=rect(0,200,62,77,"ff7692")
	rock=rect(0,0,54,42,"ffb952")
	for i in 3:
		var n=ColorRect.new()
		n.color=Color("b9f9f2" if i==0 else "fff4d7")
		n.position=[Vector2(7,22),Vector2(5,3),Vector2(44,3)][i]
		n.size=Vector2(48,18) if i==0 else Vector2(12,8)
		car.add_child(n)
	runner=0.
	lane=1
	rounds=0
	var r=v.row(3)
	for i in 3:v.btn(r,["Izquierda","Centro","Derecha"][i],steer.bind(i))
	v.btn(v.row(4),"Salir",console)
func rect(x,y,w,h,color):
	var n=ColorRect.new()
	n.size=Vector2(w,h)
	n.position=Vector2(x,y)
	n.color=Color(color)
	track.add_child(n)
	return n
func steer(i):lane=i
func shoot(i,center):
	var a=shots[i]
	if a[1]>0:return
	v.close()
	g.mora.rotation.y=PI
	g.mora.pose("Saltar" if i else "Bailar",.64)
	a[1]=.001
	a[2]=center
	g.pitch=.37
	g.yaw=0.
	g.radius=7.
func court(k):
	v.panel(k+"   •   "+str(v.afternoon.d.goals if k=="Fútbol" else v.afternoon.d.baskets))
	var r=v.row(1)
	v.btn(r,"Al centro",shoot.bind(int(k=="Básquet"),true),"ffdd9f")
	v.btn(r,"Al costado",shoot.bind(int(k=="Básquet"),false))
	v.btn(v.row(4),"Volver",v.close)
func tick(dt):
	var p=g.mora.position
	if v.travel and previous.distance_to(p)<1.:
		turn+=previous.distance_to(p)/.32
		for wheel in v.c.wheels:wheel.rotation.x=turn
		pedals.rotation.x=turn*.45
	previous=p
	for id in pets:
		var n=pets[id]
		n.visible=v.afternoon.d["has"+id]
		if not n.visible:continue
		var dst=p+Vector3(-.8,1.7+.2*sin(g.time*3),.13) if id=="Loro" else g.luma.position+Vector3(-.65,0,.3)
		var dir=dst-n.position
		n.rotation.y=atan2(dir.x,dir.z)
		n.position=n.position.move_toward(dst,dt*(5 if id=="Loro" else 1.4))
	if is_instance_valid(track) and track.get_parent()==g.sheet:
		car.position.x=lane*167+52
		rock.position.x=obstacle*167+56
		runner+=dt*(110+mini(rounds*6,120))
		rock.position.y=runner
		if runner>=235:
			if lane!=obstacle:
				rounds+=1
				v.afternoon.d.races=maxi(rounds,v.afternoon.d.races)
				g.sound.play("clic")
			else:rounds=0
			runner=0.
			obstacle=randi()%3
	for i in 2:
		var a=shots[i]
		if a[1]<=0:continue
		var b=a[0]
		var old=b.position
		a[1]+=dt
		var u=minf(1.,a[1]/1.4)
		var x=0. if a[2] else u*2.2
		b.position=Vector3(x,.34+u*(1.-u)*(13. if i else 3.),4.92-u*(5.16 if i else 5.35))
		b.rotate_x(-dt*9.)
		if i and old.y>2.15 and b.position.y<=2.15 and Vector2(x,b.position.z-.65).length()<.44:
			v.afternoon.d.baskets+=1
			g.say("¡Doble!")
			g.sound.play("clic")
		if a[1]<=1.4 and not i and old.z>0 and b.position.z<=0 and abs(x)<1.63:
			v.afternoon.d.goals+=1
			g.say("¡Gol!")
			g.sound.play("clic")
		if a[1]>1.4:
			var t=minf(1.,a[1]-1.4)
			b.position=b.position.lerp(Vector3(0,.34,4.92),t)
			b.position.y+=.5*abs(sin(t*TAU))*(1.-t)
			if t>=1:a[1]=0.
