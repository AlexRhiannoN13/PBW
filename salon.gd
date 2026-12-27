extends Control
# Salón de juegos: cada mesa o maquinita se juega de verdad, con el dedo.
# La cancha mide 100 x 140 y entra parada en cualquier pantalla.
# Un juego nuevo necesita empezar_X, mover_X y dibujar_X, y su nombre en JUEGOS.
const JUEGOS={"Pool":"pool","Ping pong":"pong","Metegol":"meta","Pinball":"pin","Estrellas":"estrellas","Topos":"topos","Ladrillos":"ladrillos"}
const FONDO={"pool":"2f9c74","pong":"3f7fd0","meta":"58b368","pin":"5a3f9e","estrellas":"2d2a66","topos":"8fd07a","ladrillos":"3a2f70"}
const W=100.
const H=140.
var g
var sheet
var name_now=""
var kind=""
var records={}
var fingers={}
var point=Vector2(50,110)
var clock=0.
var score=0
var rival=0
var lives=3
var over=0.
var won=false
var balls=[]
var parts=[]
var sparks=[]
var ball=Vector2.ZERO
var speed=Vector2.ZERO
var paddle=50.
var foe=50.
var wait=0.
var aim=null
var origin=Vector2.ZERO
var unit=1.
var left=0.
var right=0.
var shots=0
# Peloteo largo: Luma se cansa y llega más tarde.
var rally=0
var slip=9

func active():return is_instance_valid(sheet) and sheet==g.sheet and kind!=""

func open(k):
	name_now=k
	kind=JUEGOS[k]
	if get_parent():get_parent().remove_child(self)
	g.close_panel()
	g.modal("2a1840e0")
	sheet=g.sheet
	sheet.set_meta("salon",true)
	sheet.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	restart()

func low():return false
func leave():
	kind=""
	if get_parent():get_parent().remove_child(self)
	sheet=null
	g.close_panel()
	if g.house.activity=="Salón":g.house.end_action()
	g.save()

func restart():
	fingers.clear()
	balls.clear()
	parts.clear()
	sparks.clear()
	score=0
	rival=0
	lives=3
	over=0.
	won=false
	clock=0.
	wait=.8
	aim=null
	shots=0
	paddle=50.
	foe=50.
	point=Vector2(50,110)
	call("empezar_"+kind)
	place()

func finish(good):
	if over>0.:return
	over=.001
	won=good
	g.sound.play("timbre" if good else "clic")
	g.world.fun=1.
	records[name_now]=maxi(int(records.get(name_now,0)),score)
	for i in 34 if good else 0:burst(Vector2(randf()*W,randf_range(20,90)),1)

func burst(p,n=8):
	for i in n:sparks.append({"p":p,"v":Vector2.from_angle(randf()*TAU)*randf_range(10,46),"t":randf_range(.3,.8),"c":["ffd257","ff8fb7","8be0c4","b39cf5"][randi()%4]})

func point_to(p):return (p-origin)/unit
func close_button():return Vector2(origin.x+W*unit-34,origin.y-44)
func again_button():return origin+Vector2(W*.5,H*.72)*unit

func handle(e):
	if not active():return false
	var mouse=e is InputEventMouseButton or e is InputEventMouseMotion
	if mouse and e.device==-1:return true
	var moving=e is InputEventScreenDrag or e is InputEventMouseMotion
	if not mouse and not moving and not e is InputEventScreenTouch:return false
	var id=999 if mouse else e.index
	var p=point_to(e.position)
	if moving:
		if fingers.has(id):fingers[id]=p;point=p
		return true
	if e.pressed:
		if close_button().distance_to(e.position)<54.:leave();return true
		if over>.5:
			if again_button().distance_to(e.position)<90.:restart()
			return true
		fingers[id]=p
		point=p
		if has_method("tocar_"+kind):call("tocar_"+kind,p)
	else:
		fingers.erase(id)
		if has_method("soltar_"+kind):call("soltar_"+kind,p)
	return true

func beat(dt):
	if not active():return
	dt=minf(dt,.05)
	clock+=dt
	wait=maxf(0.,wait-dt)
	for i in range(sparks.size()-1,-1,-1):
		var s=sparks[i]
		s.p+=s.v*dt
		s.v.y+=60.*dt
		s.t-=dt
		if s.t<=0.:sparks.remove_at(i)
	if over>0.:over+=dt
	else:
		# Pasos cortos: una pelota rápida nunca atraviesa una pared.
		for i in 5:
			if over<=0.:call("mover_"+kind,dt/5.)
		# Un partido no dura más de dos minutos: gana quien va adelante, y el empate vale como triunfo.
		if over<=0. and kind in ["pong","meta"] and clock>120. and (score!=rival or clock>150.):finish(score>=rival)
	queue_redraw()

# Pool: se tira de la bola blanca hacia atrás y se suelta.
const HOLES=[Vector2(7,7),Vector2(93,7),Vector2(4,70),Vector2(96,70),Vector2(7,133),Vector2(93,133)]
func empezar_pool():
	balls.append({"p":Vector2(50,108),"v":Vector2.ZERO,"c":"ffffff","n":0,"in":false})
	var i=1
	for row in 3:
		for j in row+1:
			balls.append({"p":Vector2(50+(j-row*.5)*8.6,42-row*7.6),"v":Vector2.ZERO,"c":["ffd257","4f8fe8","f0604f","9a6be0","ff9a4d","49b87a"][i-1],"n":i,"in":false})
			i+=1
func still():
	for b in balls:
		if not b["in"] and b.v.length()>1.:return false
	return true
func tocar_pool(p):
	if still() and not balls[0]["in"]:aim=p
func soltar_pool(p):
	if aim==null:return
	var pull=aim-p
	aim=null
	if pull.length()<5.:return
	balls[0].v=pull.limit_length(42.)*5.2
	shots+=1
	g.sound.play("madera")
func mover_pool(dt):
	for b in balls:
		if b["in"]:continue
		b.p+=b.v*dt
		b.v=b.v*(1.-.85*dt)
		if b.v.length()<2.5:b.v=Vector2.ZERO
		for hole in HOLES:
			if b.p.distance_to(hole)<7.:
				b["in"]=true
				b.v=Vector2.ZERO
				if b.n:score+=1;burst(hole);g.sound.play("timbre")
				else:g.sound.play("agua")
				break
		if b["in"]:continue
		for axis in 2:
			var end=[W,H][axis]-9.
			if b.p[axis]<9. or b.p[axis]>end:
				b.p[axis]=clampf(b.p[axis],9.,end)
				b.v[axis]*=-.86
	for i in balls.size():
		for j in range(i+1,balls.size()):
			var a=balls[i]
			var b=balls[j]
			if a["in"] or b["in"]:continue
			var d=b.p-a.p
			if d.length()<8. and d.length()>.001:
				var n=d.normalized()
				var push=(8.-d.length())*.5
				a.p-=n*push
				b.p+=n*push
				var k=(a.v-b.v).dot(n)
				if k>0.:
					a.v-=n*k*.96
					b.v+=n*k*.96
					if k>12.:g.sound.play("clic")
	if balls[0]["in"] and still():
		balls[0]["in"]=false
		balls[0].p=Vector2(50,108)
		while balls.slice(1).any(func(b):return not b["in"] and b.p.distance_to(balls[0].p)<8.):balls[0].p.x+=8.5
	if score==6:finish(true)
func dibujar_pool():
	rect(0,0,W,H,"9a5b3c",5)
	rect(5,5,90,130,"2f9c74",3)
	rect(8,8,84,124,"38ad82",2)
	for hole in HOLES:dot(hole,5.6,"1f2a3a")
	for b in balls:
		if b["in"]:continue
		dot(b.p+Vector2(.8,1.2),4.,Color(0,0,0,.2))
		ring(b.p,4.,b.c)
		dot(b.p-Vector2(1.2,1.4),1.1,Color(1,1,1,.8))
		if b.n:
			dot(b.p,1.9,"ffffff")
			text(str(b.n),b.p,3.4,"3a2433")
	if aim!=null and fingers.size():
		var pull=(aim-point).limit_length(42.)
		if pull.length()>5.:
			var way=pull.normalized()
			for i in 9:dot(balls[0].p+way*(8.+i*5.),.9,Color(1,1,1,.9-.08*i))
			line(balls[0].p-way*(6.+pull.length()*.3),balls[0].p-way*(52.+pull.length()*.3),"e9b36f",2.2)
	elif shots==0 and over<=0.:finger(balls[0].p+Vector2(0,24.*fmod(clock,1.4)/1.4))

# Ping pong contra Luma, a cinco.
func empezar_pong():serve(1)
func serve(way):
	ball=Vector2(50,70)
	speed=Vector2(randf_range(-18,18),52.*way)
	rally=0
	wait=.7
func mover_pong(dt):
	if fingers.size():paddle=move_toward(paddle,clampf(point.x,11,89),dt*260.)
	foe=move_toward(foe,clampf(ball.x+13.*sin(clock*1.3),11,89),dt*maxf(9.,27.+5.*(score-rival)-rally*2.2))
	if wait>0.:return
	ball+=speed*dt
	if ball.x<4. or ball.x>96.:
		ball.x=clampf(ball.x,4,96)
		speed.x*=-1.
	for side in 2:
		var y=126. if side==0 else 14.
		var x=paddle if side==0 else foe
		var coming=speed.y>0. if side==0 else speed.y<0.
		if coming and absf(ball.y-y)<3.4 and absf(ball.x-x)<13.:
			rally+=1
			speed.y=-signf(speed.y)*minf(112.,absf(speed.y)*1.05+1.)
			speed.x=clampf((ball.x-x)*5.2+speed.x*.3,-70,70)
			g.sound.play("clic")
			burst(ball,3)
	if ball.y<0. or ball.y>H:
		if ball.y<0.:score+=1;burst(Vector2(50,30),12);g.sound.play("timbre")
		else:rival+=1;g.sound.play("gato")
		if score>=5 or rival>=5:finish(score>=5)
		else:serve(-1 if ball.y>0. else 1)
func bat(x,y,c):
	line(Vector2(x,y),Vector2(x,y+(11 if y>70 else -11)),"c98354",4.)
	ring(Vector2(x,y),11.5,c,.62)
func dibujar_pong():
	rect(0,0,W,H,"3f7fd0",4)
	for s in [2.,W-3.2]:rect(s,2,1.2,H-4,"ffffff",0)
	for s in [2.,H-3.2]:rect(2,s,W-4,1.2,"ffffff",0)
	line(Vector2(50,3),Vector2(50,H-3),Color(1,1,1,.5),.8)
	rect(-2,69,W+4,2.6,"ffffff",1)
	bat(foe,14,"ffb15e")
	icon("Luma",Vector2(foe,14),13.)
	bat(paddle,126,"ff6f91")
	dot(ball+Vector2(1,2.2),2.6,Color(0,0,0,.25))
	ring(ball,2.7,"fff6d8")
	if clock<2. and fingers.is_empty():finger(Vector2(50+26*sin(clock*3.),126))

# Metegol: las varillas siguen al dedo y patean solas para adelante.
func rods():return [[124.,[50.],1],[98.,[26.,50.,74.],1],[60.,[18.,39.,61.,82.],1],[80.,[24.,50.,76.],-1],[42.,[34.,66.],-1],[16.,[50.],-1]]
func empezar_meta():serve(1)
func mover_meta(dt):
	if fingers.size():paddle=move_toward(paddle,clampf(point.x,34,66),dt*170.)
	foe=move_toward(foe,clampf(ball.x,34,66),dt*maxf(5.,20.+3.*score-rally*.5))
	if wait>0.:return
	ball+=speed*dt
	speed=speed.limit_length(112.)
	if absf(speed.y)<20.:speed.y=20.*(1. if speed.y>=0. else -1.)
	if ball.x<5. or ball.x>95.:
		ball.x=clampf(ball.x,5,95)
		speed.x*=-.95
	var mouth=ball.x>29. and ball.x<71.
	if (ball.y<6. or ball.y>H-6.) and not mouth:
		ball.y=clampf(ball.y,6,H-6)
		speed.y*=-1.
		# El rebote del fondo va hacia el medio, así no repite siempre el mismo camino.
		speed.x=(50.-ball.x)*randf_range(.4,1.1)
	for r in rods():
		var shift=(paddle if r[2]>0 else foe)-50.
		for x in r[1]:
			var p=Vector2(x+shift*(1. if r[1].size()==1 else .55),r[0])
			# Con el peloteo largo, a Luma se le empieza a escapar la pelota.
			if ball.distance_to(p)<6.6 and (r[2]>0 or rally<slip):
				var n=(ball-p).normalized()
				ball=p+n*6.7
				rally+=1
				if rally>slip+7:rally=0;slip=randi_range(5,11)
				speed=Vector2(n.x*44.+randf_range(-14,14),-r[2]*(84.+3.*score))
				g.sound.play("madera")
				burst(ball,2)
	if ball.y<-3. or ball.y>H+3.:
		var goal=ball.y<0.
		if goal:score+=1;burst(Vector2(50,14),16);g.sound.play("timbre")
		else:rival+=1;g.sound.play("gato")
		if score>=5 or rival>=5:finish(score>=5)
		else:serve(-1 if goal else 1)
func dibujar_meta():
	rect(-3,-3,W+6,H+6,"b9754b",5)
	rect(0,0,W,H,"58b368",2)
	for i in 5:rect(0,i*28,W,14,"63c074",0)
	circle_line(Vector2(50,70),15.,Color(1,1,1,.7),.9)
	line(Vector2(0,70),Vector2(W,70),Color(1,1,1,.7),.9)
	rect(29,-3,42,5,"fff6e0",1)
	rect(29,H-2,42,5,"fff6e0",1)
	for r in rods():
		line(Vector2(-6,r[0]),Vector2(W+6,r[0]),"dfe6f2",1.8)
		var shift=(paddle if r[2]>0 else foe)-50.
		for x in r[1]:
			var p=Vector2(x+shift*(1. if r[1].size()==1 else .55),r[0])
			var c="ff6f91" if r[2]>0 else "4f8fe8"
			rect(p.x-5.4,p.y-3.7,10.8,7.4,"4a2a5e",2.6)
			rect(p.x-4.7,p.y-3.,9.4,6.,c,2.2)
			rect(p.x-1.6,p.y-r[2]*5.2-1.5,3.2,3.,"4a2a5e",1.2)
			ring(p,2.3,"ffd9b8")
	dot(ball+Vector2(.6,1),3.,Color(0,0,0,.2))
	ring(ball,3.,"ffffff")
	if clock<2. and fingers.is_empty():finger(Vector2(50+20*sin(clock*3.),112))

# Pinball: tocar a la izquierda o a la derecha mueve cada paleta.
func empezar_pin():
	parts=[[Vector2(30,42),8.,"ff8fb7",0.],[Vector2(68,36),8.,"ffd257",0.],[Vector2(49,62),8.5,"7fd6c0",0.],[Vector2(20,76),4.5,"b39cf5",0.],[Vector2(80,74),4.5,"b39cf5",0.]]
	launch()
func launch():
	ball=Vector2(randf_range(38,62),12)
	speed=Vector2(randf_range(-22,22),8)
	wait=.6
func flips():
	var a=0.
	var b=0.
	for p in fingers.values():
		if p.x<50.:a=1.
		else:b=1.
	return [a,b]
func tocar_pin(_p):g.sound.play("madera")
func flipper(s):
	var pivot=Vector2(50-s*31,118)
	var u=left if s>0 else right
	return [pivot,pivot+Vector2(s*24.*cos(lerpf(.45,-.5,u)),24.*sin(lerpf(.45,-.5,u)))]
func bounce_line(a,b,r,push=0.):
	var q=Geometry2D.get_closest_point_to_segment(ball,a,b)
	var d=ball-q
	if d.length()>=r or d.length()<.0001:return false
	var n=d.normalized()
	ball=q+n*(r+.02)
	var k=speed.dot(n)
	if k<0.:speed-=n*k*1.55
	speed+=n*push
	return true
func mover_pin(dt):
	var want=flips()
	var before=[left,right]
	left=move_toward(left,want[0],dt*13.)
	right=move_toward(right,want[1],dt*13.)
	for p in parts:p[3]=maxf(0.,p[3]-dt*4.)
	if wait>0.:return
	speed.y+=74.*dt
	speed=speed.limit_length(135.)
	ball+=speed*dt
	if ball.x<5.:ball.x=5.;speed.x=absf(speed.x)*.8
	if ball.x>95.:ball.x=95.;speed.x=-absf(speed.x)*.8
	if ball.y<5.:ball.y=5.;speed.y=absf(speed.y)*.8
	for p in parts:
		var d=ball-p[0]
		if d.length()<p[1]+3.:
			var n=d.normalized()
			ball=p[0]+n*(p[1]+3.05)
			speed=speed.bounce(n)*.5+n*58.
			p[3]=1.
			score+=10
			burst(ball,4)
			g.sound.play("clic")
	bounce_line(Vector2(3,98),Vector2(19,117),3.)
	bounce_line(Vector2(97,98),Vector2(81,117),3.)
	for s in [1,-1]:
		var f=flipper(s)
		var rising=(left>before[0] if s>0 else right>before[1])
		bounce_line(f[0],f[1],4.4,56. if rising else 0.)
	if ball.y>H+6.:
		lives-=1
		g.sound.play("agua")
		if lives<=0:finish(score>=100)
		else:launch()
func dibujar_pin():
	rect(-3,-3,W+6,H+6,"ff8f7a",7)
	rect(0,0,W,H,"5a3f9e",5)
	for i in 26:dot(Vector2(fmod(i*37.,96.)+2,fmod(i*53.,134.)+3),.5+.4*sin(clock*3.+i),"ffe9a8")
	for p in parts:
		dot(p[0],p[1]+2.4+2.*p[3],Color(1,1,1,.25+.5*p[3]))
		ring(p[0],p[1],p[2])
		star(p[0],p[1]*.55,"ffffff")
	for s in [-1,1]:line(Vector2(50+s*47,98),Vector2(50+s*31,117),"ffbe4d",3.)
	for s in [1,-1]:
		var f=flipper(s)
		line(f[0],f[1],"5a3168",9.)
		line(f[0],f[1],"ffd257",6.4)
		dot(f[0],2.,"ff8fb7")
	ring(ball,3.,"e6ecf7")
	dot(ball-Vector2(.9,.9),.9,"ffffff")
	for i in lives:ring(Vector2(8+i*7,134),2.2,"e6ecf7")
	if clock<3.:
		finger(Vector2(20,124+3*sin(clock*6)))
		finger(Vector2(74,124-3*sin(clock*6)))

# Fichín 1: juntar estrellas y esquivar nubes.
func empezar_estrellas():pass
func mover_estrellas(dt):
	if fingers.size():paddle=move_toward(paddle,clampf(point.x,10,90),dt*230.)
	if wait<=0.:
		wait=maxf(.34,.85-clock*.01)
		parts.append([Vector2(randf_range(8,92),-6),randf()<.24])
	for i in range(parts.size()-1,-1,-1):
		var p=parts[i]
		p[0].y+=dt*(34.+minf(34.,clock*.7))
		if absf(p[0].y-124.)<7. and absf(p[0].x-paddle)<13.:
			if p[1]:
				lives-=1
				g.sound.play("agua")
			else:
				score+=1
				g.sound.play("clic")
				burst(p[0],5)
			parts.remove_at(i)
		elif p[0].y>H+6.:parts.remove_at(i)
	if lives<=0:finish(score>=15)
	elif score>=30:finish(true)
func dibujar_estrellas():
	rect(0,0,W,H,"2d2a66",5)
	for i in 40:dot(Vector2(fmod(i*37.,98.)+1,fmod(i*53.+clock*6.*(1+i%3),H)),.4+.25*(i%3),"cfc8ff")
	dot(Vector2(80,20),9.,"ffe9a8")
	for p in parts:
		if p[1]:
			for j in 3:dot(p[0]+Vector2((j-1)*4.4,-1.6 if j==1 else 0),4.,"8f97b8")
			line(p[0]+Vector2(0,3),p[0]+Vector2(-2,8),"ffd257",1.2)
		else:star(p[0],5.4,"ffd257")
	icon("Luma",Vector2(paddle,115),20.)
	rect(paddle-13,120,26,11,"ff8fb7",4)
	for i in 4:line(Vector2(paddle-10+i*6.6,122),Vector2(paddle-10+i*6.6,129),"ffd0e0",1.)
	hearts()
	if clock<2. and fingers.is_empty():finger(Vector2(50+26*sin(clock*3.),126))

# Fichín 2: asoman animales y hay que tocarlos.
func empezar_topos():
	for j in 4:
		for i in 3:parts.append([Vector2(20+i*30,32+j*28),0.,0])
	lives=30
func tocar_topos(p):
	for a in parts:
		if a[1]>.15 and a[2]<3 and a[0].distance_to(p)<14.:
			score+=1
			a[1]=minf(a[1],.12)
			a[2]=3
			burst(a[0],7)
			g.sound.play("clic")
			return
func mover_topos(dt):
	for a in parts:a[1]=maxf(0.,a[1]-dt)
	if wait<=0.:
		wait=maxf(.4,.95-score*.016)
		var free=parts.filter(func(a):return a[1]<=0.)
		if free.size():
			var a=free[randi()%free.size()]
			a[1]=maxf(.8,1.7-score*.02)
			a[2]=randi()%3
	if clock>=30.:finish(score>=15)
func dibujar_topos():
	rect(0,0,W,H,"8fd07a",5)
	for i in 24:line(Vector2(fmod(i*31.,96.)+2,fmod(i*47.,134.)+3),Vector2(fmod(i*31.,96.)+3,fmod(i*47.,134.)-1),"6fb95f",1.)
	for a in parts:
		var h=smoothstep(0.,.18,a[1])
		oval(a[0]+Vector2(0,8),12.5,.42,"6a4a35")
		oval(a[0]+Vector2(0,8.6),10.5,.36,"4a3226")
		if h>0.:
			var p=a[0]+Vector2(0,6.-10.*h)
			var c=["c98f63","ffffff","ffb15e"][mini(a[2],2)]
			for s in [-1,1]:ring(p+Vector2(s*5.4,-6.6),2.8 if a[2]!=1 else 3.4,c)
			ring(p,8.,c)
			for s in [-1,1]:dot(p+Vector2(s*2.8,-1),1.1,"3a2433")
			dot(p+Vector2(0,1.8),1.5,"ff7f96")
			oval(a[0]+Vector2(0,12.5),12.6,.36,"8fd07a")
	rect(4,3,92*(1.-clampf(clock/30.,0,1)),3.4,"ffbe4d",1.6)

# Fichín 3: romper ladrillos.
func empezar_ladrillos():
	for j in 5:
		for i in 6:parts.append([Rect2(4+i*15.5,16+j*8,14,6.4),["ff8fb7","ffb15e","ffd257","7fd6c0","8fb4ff"][j]])
	launch_low()
func launch_low():
	ball=Vector2(paddle,116)
	speed=Vector2(randf_range(-24,24),-64)
	wait=.6
func mover_ladrillos(dt):
	if fingers.size():paddle=move_toward(paddle,clampf(point.x,13,87),dt*260.)
	if wait>0.:ball.x=paddle;return
	ball+=speed*dt
	if ball.x<3. or ball.x>97.:ball.x=clampf(ball.x,3,97);speed.x*=-1.
	if ball.y<3.:ball.y=3.;speed.y=absf(speed.y)
	if speed.y>0. and absf(ball.y-122.)<3. and absf(ball.x-paddle)<15.:
		speed=Vector2((ball.x-paddle)*4.6,-1.).normalized()*0.+Vector2((ball.x-paddle)*4.2,-minf(98.,absf(speed.y)*1.02))
		g.sound.play("madera")
	for i in range(parts.size()-1,-1,-1):
		var r=parts[i][0]
		if not r.grow(2.4).has_point(ball):continue
		var d=ball-r.get_center()
		if absf(d.x)/r.size.x>absf(d.y)/r.size.y:speed.x=absf(speed.x)*signf(d.x)
		else:speed.y=absf(speed.y)*signf(d.y)
		burst(r.get_center(),5)
		parts.remove_at(i)
		score+=1
		g.sound.play("clic")
		break
	if parts.is_empty():finish(true)
	elif ball.y>H+5.:
		lives-=1
		g.sound.play("agua")
		if lives<=0:finish(false)
		else:launch_low()
func dibujar_ladrillos():
	rect(0,0,W,H,"3a2f70",5)
	for i in 30:dot(Vector2(fmod(i*37.,98.)+1,fmod(i*53.,H)),.5,"8a7fd0")
	for p in parts:
		rect(p[0].position.x,p[0].position.y,14,6.4,p[1],1.8)
		rect(p[0].position.x+1.4,p[0].position.y+1.2,9,1.2,Color(1,1,1,.45),.6)
	rect(paddle-14,121,28,5,"ffd257",2.4)
	ring(ball,2.4,"ffffff")
	hearts()
	if clock<2. and fingers.is_empty():finger(Vector2(50+26*sin(clock*3.),126))

# Dibujo común
func place():
	var room=g.hud.size
	unit=minf((room.x-28.)/(W+12.),(room.y-(330. if g.face.tall() else 132.))/H)
	origin=Vector2((room.x-W*unit)*.5,(room.y-H*unit)*.5+(24. if g.face.tall() else 46.))
func at(p):return origin+p*unit
func rect(x,y,w,h,c,r=0.):
	var s=StyleBoxFlat.new()
	s.bg_color=Color(c)
	s.set_corner_radius_all(int(r*unit))
	draw_style_box(s,Rect2(at(Vector2(x,y)),Vector2(w,h)*unit))
func dot(p,r,c):draw_circle(at(p),r*unit,Color(c),true,-1.,true)
func oval(p,r,squish,c):
	draw_set_transform(at(p),0.,Vector2(1,squish))
	draw_circle(Vector2.ZERO,r*unit,Color(c),true,-1.,true)
	draw_set_transform(Vector2.ZERO)
func ring(p,r,c,squish=1.):
	oval(p,r+.7,squish,"4a2a5e")
	oval(p,r,squish,c)
func line(a,b,c,w):draw_line(at(a),at(b),Color(c),w*unit,true)
func circle_line(p,r,c,w):draw_arc(at(p),r*unit,0,TAU,48,Color(c),w*unit,true)
func star(p,r,c):
	var pts=PackedVector2Array()
	for i in 10:pts.append(at(p+Vector2.from_angle(i*PI/5.-PI/2)*(r if i%2==0 else r*.48)))
	draw_colored_polygon(pts,Color(c))
func text(t,p,size_now,c):
	var font=get_theme_default_font()
	draw_string(font,at(p)+Vector2(-200,size_now*unit*.36),t,HORIZONTAL_ALIGNMENT_CENTER,400,int(size_now*unit),Color(c))
func icon(k,p,size_now):
	var tex=g.signs.get_icon(k)
	if tex:draw_texture_rect(tex,Rect2(at(p)-Vector2.ONE*size_now*.5*unit,Vector2.ONE*size_now*unit),false)
func finger(p):icon("Dedo",p+Vector2(4,6),17.)
func hearts():
	for i in lives:
		for s in [-1,1]:dot(Vector2(8+i*8+s*1.3,133),1.9,"ff7f96")
		draw_colored_polygon(PackedVector2Array([at(Vector2(4.9+i*8,133.6)),at(Vector2(11.1+i*8,133.6)),at(Vector2(8+i*8,137.6))]),Color("ff7f96"))

func _draw():
	if kind=="":return
	place()
	rect(-6,-6,W+12,H+12,"ffffff",8)
	rect(-4.6,-4.6,W+9.2,H+9.2,FONDO[kind],7)
	call("dibujar_"+kind)
	for s in sparks:dot(s.p,.8+1.4*s.t,s.c)
	# Marcador
	var y=origin.y-46.
	var mid=origin.x+W*unit*.5
	var versus=kind in ["pong","meta"]
	draw_style_box(g.face.pill("ffffff"),Rect2(mid-130,y-36,260,72))
	var font=get_theme_default_font()
	var label=str(score)+"   ·   "+str(rival) if versus else str(score)
	draw_string(font,Vector2(mid-130,y+18),label,HORIZONTAL_ALIGNMENT_CENTER,260,50,Color("6a3f8c"))
	if versus:draw_texture_rect(g.signs.get_icon("Luma"),Rect2(mid+78,y-24,48,48),false)
	var x=close_button()
	draw_circle(x,36,Color("ff8fa8"),true,-1.,true)
	draw_arc(x,36,0,TAU,40,Color.WHITE,4.,true)
	for s in [-1,1]:draw_line(x+Vector2(-13,-13*s),x+Vector2(13,13*s),Color.WHITE,7.,true)
	if over>.5:
		var u=smoothstep(.5,.9,over)
		rect(14,34,72,84,Color(1,1,1,.96*u),8)
		icon("Luma",Vector2(50,56),30.)
		for i in 3:
			var got=won or i<clampi(int(score/6.),0,2)
			star(Vector2(30+i*20,79-(4 if i==1 else 0)),8.*u,"ffd257" if got else "ddd3ec")
		text(("¡Ganaste!" if won else "¡Casi!"),Vector2(50,91),8.,"6a3f8c")
		var q=again_button()
		draw_circle(q+Vector2(0,20),62,Color("6fd6a4"),true,-1.,true)
		draw_texture_rect(g.signs.get_icon("Girar"),Rect2(q+Vector2(-36,-16),Vector2(72,72)),false)
