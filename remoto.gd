extends "res://tarjeta.gd"
# Control remoto de cualquier tele: programas con dibujo, volumen, luces y apagado.
const PROGRAMAS=["Luma TV","El tiempo","Mini Chef","Galería","Noticias"]
var hit=0.
func setup(game):g=game
func receiver():return g.cinema if g.house.upper else g.channel
func current():return g.cinema.channel if g.house.upper else g.rooms.channel
func open_tv():
	g.autofocus()
	g.radius=9.5
	open_card("Tele")
func tile(i):return Rect2(1+(i%3)*53.4,2+floori(i/3.)*34,51,31)
func key(i):return Rect2(1+i*40.2,72,37.6,26)
func toca(p,_id):
	hit=1.
	for i in 5:
		if tile(i).has_point(p):
			g.act(PROGRAMAS[i])
			burst(tile(i).get_center(),10)
			return
	# El sexto cuadro es la foto de Mora en la pared.
	if tile(5).has_point(p):
		g.set_program(1)
		burst(tile(5).get_center(),10)
		return
	if key(0).has_point(p):g.act("Volumen")
	elif key(1).has_point(p):g.act("Luces")
	elif key(2).has_point(p):
		if g.house.upper:g.house.stations.Oso.rotation.y+=.8
		leave()
		g.vida.action("Con Luma") if not g.house.upper else g.sala.choose()
		return
	elif key(3).has_point(p):g.set_program(0)
	else:return
	g.sound.play("clic")
	burst(p,5)
func late(dt):
	hit=maxf(0.,hit-dt*3.)
	g.mora.rotation.y=lerp_angle(g.mora.rotation.y,PI,.1)
	g.mora.limbs[1].rotation.x=-1.4*hit
func closed():g.autofocus()
func pinta():
	for i in 6:
		var r=tile(i)
		var on=current()==(i+2 if i<5 else 1)
		rect(r.position.x-1,r.position.y-1,r.size.x+2,r.size.y+2,"ffbe4d" if on else "e6d7f7",4,on)
		picture(i,r)
	rect(key(0).position.x,72,37.6,26,"d9f4cf",6,true)
	poly([Vector2(6,81),Vector2(10,81),Vector2(15,76),Vector2(15,94),Vector2(10,89),Vector2(6,89)],"3f8f5f")
	for i in 4:rect(19+i*4.6,91-i*4,3.4,4+i*4,"3fbf83" if receiver().volume>i*.25+.01 else "b9dcc0",1)
	rect(key(1).position.x,72,37.6,26,"fff0b8" if receiver().leds else "e6e0ee",6,true)
	for i in 5:dot(Vector2(48+i*5,85+(i%2)*3-1),2.6,["ff6f86","ffd257","8fd86f","6fd0ff","c9a9ec"][i] if receiver().leds else "b9b0c8")
	rect(key(2).position.x,72,37.6,26,"ffe3c4",6,true)
	if g.house.upper:
		var tex=g.vida.icon("Cine")
		if tex:icon("Cine",key(2).get_center(),20)
	else:icon("Luma",key(2).get_center(),20)
	rect(key(3).position.x,72,37.6,26,"ffb3bf",6,true)
	draw_arc(at(key(3).get_center()),7*unit,-PI/2+.6,PI*1.5-.6,30,Color("b8324e"),2.4*unit,true)
	line(key(3).get_center()+Vector2(0,-9),key(3).get_center()+Vector2(0,-1),"b8324e",2.4)
func picture(i,r):
	var p=r.get_center()
	rect(r.position.x,r.position.y,r.size.x,r.size.y,["97e0a5","89d6ed","ffc9b8","fff2dc","d9c8ff","ffe3ee"][i],3)
	match i:
		0:
			cat(p+Vector2(-6,2),1.)
			dot(p+Vector2(13,6-9*absf(sin(clock*3.))),4,"f84d77")
		1:
			dot(p+Vector2(-8,-3),8,"ffd94f")
			for j in 3:dot(p+Vector2(4+j*6,4-(j%2)*4),6,"ffffff")
		2:
			dot(p+Vector2(0,5),13,"ffffff",.5)
			dot(p+Vector2(0,1),9,"e9a75c",.6)
			for j in 3:dot(p+Vector2(-5+j*5,-1),2,"ef385a")
		3:
			rect(p.x-14,p.y-10,28,20,"c98354",1)
			draw_texture_rect(g.studio.tex,Rect2(at(p+Vector2(-12.5,-8.5)),Vector2(25,17)*unit),false)
		4:
			cat(p+Vector2(-11,1),.9)
			rect(p.x+1,p.y-8,21,14,"ffffff",3)
			for j in 3:line(p+Vector2(5,-4+j*3.4),p+Vector2(18-j*3,-4+j*3.4),"9a86b8",1.2)
		5:
			for j in 5:dot(p+Vector2.from_angle(j*TAU/5.+clock*.4)*7,4.4,["ff8fb7","ffd257","8fd3b6","9fb8ff","c9a9ec"][j])
			dot(p,4,"fff6de")
func cat(p,s):
	dot(p,8*s,"c96a30")
	for i in 3:dot(p+Vector2(0,-6.+i*2.6)*s,1.7*s,"fff8ee")
	for e in [-1,1]:for i in 2:dot(p+Vector2(e*8,-2.+i*3.6)*s,3.*s,"99451f")
	for e in [-1,1]:
		dot(p+Vector2(e*3,-1)*s,1.2*s,"40264b")
		dot(p+Vector2(e*1.7,2.6)*s,2.2*s,"fff3e2")
	dot(p+Vector2(0,1.4)*s,.9*s,"723b57")
