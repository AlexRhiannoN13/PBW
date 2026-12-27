extends "res://tarjeta.gd"
# La caja del súper: pasar cada producto por el lector, pagar y llevarse las bolsas.
const BILLETES=[50,20,10,5,1]
var puesto=0
var paso=0
var pos=Vector2.ZERO
var agarrado=false
var solo=0.
var luz=0.
var plata=0
var bolsa=[]
var tarjeta=-1.
var listo=false
func setup(game):g=game
func item():return g.home.items[["Caja","Caja 2","Caja 3"][puesto]]
func foco():return item().global_position+Vector3(0,0,-.5)
func fase():
	if g.vida.state.paid:return "bolsas"
	return "pago" if g.vida.afternoon.d.due else "cinta"
func abrir(i=0):
	var v=g.vida
	if v.state.basket.is_empty():
		g.turno.soltar()
		if v.state.paid:v.state.paid=false
		else:g.say("Elegí productos en las góndolas")
		return
	puesto=i
	paso=0
	plata=0
	bolsa=[]
	tarjeta=-1.
	solo=0.
	agarrado=false
	pos=Vector2(178,54)
	v.scanning=fase()=="cinta"
	open_card(["Vera","Otto","Mía"][puesto])
	g.mora.path.clear()
	g.mora.rotation.y=0.
	g.free_cam=false
	g.yaw=PI-.7
	g.pitch=.41
	g.radius=9.
	producto()
func closed():
	g.vida.scanning=false
	for n in g.city.checkout.get_children():n.free()
	g.vida.afternoon.label.text=""
	g.turno.soltar()
	g.autofocus()
func producto():
	var c=g.city
	for n in c.checkout.get_children():n.free()
	if fase()!="cinta" or paso>=g.vida.state.basket.size():return
	if c.checkout.get_parent()!=item():c.checkout.reparent(item(),false)
	c.checkout.position=Vector3(1.48,1.12,0)
	c.fruit(c.checkout,g.vida.state.basket[paso],0,0,0,1.2)
func toca(p,_id):
	var v=g.vida
	match fase():
		"cinta":
			if p.distance_to(pos)<20.:
				agarrado=true
				solo=0.
		"pago":
			if tarjeta>=0.:return
			if Rect2(2,62,46,36).has_point(p):
				tarjeta=0.
				g.sound.play("clic")
				return
			for i in 5:
				if billete(i).has_point(p):
					plata+=BILLETES[i]
					g.sound.play("clic")
					burst(Vector2(104,45),5,["8fd86f","ffd257"])
					if plata>=v.afternoon.total():
						var amount=plata
						cobrar(amount)
					return
			if Rect2(56,30,100,26).has_point(p):plata=0
		"bolsas":
			if Rect2(4,30,72,62).has_point(p):llevar(false)
			elif Rect2(84,30,72,62).has_point(p):llevar(true)
func arrastra(p,_id):
	if agarrado:
		pos=pos.lerp(Vector2(clampf(p.x,20,150),clampf(p.y,30,66)),.6)
		if pos.x<74.:pasar()
func suelta(_p,_id):
	# Un toque también alcanza: el producto sigue solo por el lector.
	if agarrado:solo=9.
	agarrado=false
func billete(i):return Rect2(54+(i%3)*35,62+floori(i/3.)*19,33,17)
func pasar():
	var v=g.vida
	if fase()!="cinta" or paso>=v.state.basket.size():return
	agarrado=false
	solo=0.
	luz=1.
	bolsa.append(v.state.basket[paso])
	burst(Vector2(76,50),8)
	g.sound.note("xilo",1.8)
	paso+=1
	pos=Vector2(178,54)
	v.afternoon.label.text="$"+str(v.afternoon.total(paso))
	if paso>=v.state.basket.size():
		v.scanning=false
		v.afternoon.d.due=true
		g.save()
	producto()
func cobrar(amount):
	g.vida.afternoon.pay(amount)
	burst(Vector2(80,40),24)
	g.sound.play("timbre")
func llevar(home):
	g.vida.receive(home)
func late(dt):
	luz=maxf(0.,luz-dt*2.5)
	var c=g.city
	match fase():
		"cinta":
			if not agarrado:
				solo+=dt
				if solo>5.:pos.x=move_toward(pos.x,70,dt*95.)
				else:pos=pos.move_toward(Vector2(122,54),dt*110.)
				if pos.x<74.:pasar()
			if is_instance_valid(c.checkout):c.checkout.position.x=lerpf(-.1,1.48,clampf((pos.x-74.)/80.,0.,1.))
			g.mora.limbs[1].rotation.x=-1.3 if agarrado else -.3
		"pago":
			if tarjeta>=0.:
				tarjeta+=dt*1.5
				if tarjeta>=1.:
					tarjeta=-1.
					cobrar(0)
func pinta():
	var v=g.vida
	match fase():
		"cinta":
			rect(0,2,46,26,"3f3358",4)
			text("$"+str(v.afternoon.total(paso)),Vector2(23,15),12,"8dffc0")
			cajera(Vector2(80,22))
			rect(46,60,116,12,"5a4f70",3)
			for i in 9:line(Vector2(50+fmod(i*13-clock*16.+130.,112),61),Vector2(47+fmod(i*13-clock*16.+130.,112),71),"77698f",1.4)
			rect(68,34,15,38,"ffdb74" if luz<=0. else "ff6f86",3,true)
			rect(71,38,9,26,Color("ff3f5f",.35+.5*luz),1)
			# Bolsa con lo que ya pasó.
			for i in mini(9,bolsa.size()):icon(bolsa[bolsa.size()-1-i],Vector2(12+(i%3)*11,52-floori(i/3.)*8),13)
			poly([Vector2(3,54),Vector2(45,54),Vector2(42,90),Vector2(6,90)],"f0c591")
			line(Vector2(3,54),Vector2(45,54),"d9a066",1.6)
			icon("Luma",Vector2(24,73),18)
			for i in range(paso+1,mini(paso+3,v.state.basket.size())):icon(v.state.basket[i],Vector2(140+(i-paso-1)*16,54),13)
			if paso<v.state.basket.size():
				icon(v.state.basket[paso],pos,24+3*float(agarrado))
				if not agarrado and solo>.8 and solo<5.:
					var u=fmod(clock,1.6)/1.6
					icon("Dedo",pos.lerp(Vector2(72,56),smoothstep(.2,.9,u))+Vector2(5,9),17)
			for i in mini(20,v.state.basket.size()):dot(Vector2(56+i*5,90),1.8,"3fbf83" if i<paso else "e6d3ea")
		"pago":
			var total=v.afternoon.total()
			cajera(Vector2(22,24))
			rect(56,2,100,24,"3f3358",5)
			text("$"+str(total),Vector2(106,14),16,"8dffc0")
			rect(56,30,100,26,"fffdf0",5,true)
			text("$"+str(plata),Vector2(106,43),13,"3f8f5f" if plata else "cbb8d8")
			rect(2,62,46,36,"c9ecff",6,true)
			icon("Tarjeta",Vector2(25,80)+(Vector2(80*tarjeta,-36*tarjeta) if tarjeta>=0. else Vector2(0,1.4*sin(clock*3.))),28)
			for i in 5:
				var r=billete(i)
				if BILLETES[i]>1:rect(r.position.x,r.position.y,r.size.x,r.size.y,["d9c8ff","ffc9d9","ffe08a","b6f0c2"][i],3,true)
				else:ring(r.get_center(),8,"ffcf4a")
				text(str(BILLETES[i]),r.get_center(),9)
		"bolsas":
			text("¡Gracias!",Vector2(80,14),13)
			for i in 2:
				rect(4+i*80,30,72,62,["ffda95","a0e5d6"][i],8,true)
				var p=Vector2(40+i*80,56+1.5*sin(clock*3.+i))
				icon(["Mochila","Casa"][i],p,34)
				text(["Llevar","Enviar a casa"][i],Vector2(40+i*80,84),7)
func cajera(p):
	var look=[["e7a170","583a42","69bda7"],["bb714d","332942","8ebfee"],["ffcf98","a85839","ffaabb"]][puesto]
	dot(p+Vector2(0,14),12,look[2],.6)
	dot(p+Vector2(0,-2),13,look[1])
	dot(p+Vector2(0,1),11,look[0])
	for i in 5:dot(p+Vector2((i-2)*4.2,-8+absf(i-2.)*.6),4,look[1])
	for s in [-1,1]:
		if luz>.2:draw_arc(at(p+Vector2(s*4.2,2)),2*unit,PI,TAU,10,Color("462544"),1.2*unit,true)
		else:dot(p+Vector2(s*4.2,1.4),1.5,"462544")
		dot(p+Vector2(s*7,4.6),1.9,Color("ff7f8e88"),.7)
	draw_arc(at(p+Vector2(0,4)),3.4*unit,.25,PI-.25,14,Color("9e414c"),1.2*unit,true)
