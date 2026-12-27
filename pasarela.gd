extends "res://tarjeta.gd"
# Vestidor: disfraces de un toque y un desfile con público, luces y poses.
const DISFRACES={
	"Princesa":{"kind":1,"primary":0,"trim":2,"corona":true},
	"Hada":{"kind":5,"primary":1,"trim":3,"alas":true,"corona":true},
	"Súper Mora":{"kind":6,"primary":6,"trim":4,"boots":true},
	"Exploradora":{"kind":3,"primary":2,"trim":4,"hat":true,"boots":true,"pack":true},
	"Bailarina":{"kind":5,"primary":0,"trim":5,"bow":true},
	"Chef":{"kind":7,"primary":5,"trim":6,"hat":true}}
const POSES=["Saludar","Girar","Saltar","Reverencia","Corazón"]
const LUGAR=Vector3(-8.4,0,-3.5)
var pose=-1
var swing=0.
var wanted=0
var applause=0
var before={}
var kept=false
var finale=0.
var flashes=[]
var lamp
var worn=""
func setup(game):g=game

func build():
	var h=g.home
	var o=g.house
	# Perchero largo: abre el vestidor de siempre, ropa por ropa.
	var n=h.group("Vestidor",Vector3(-15.4,0,-4.2),3.,.8)
	g.city.sections.Vestidor=Vector3(-15.4,.055,-2.9)
	for s in [-1,1]:o.b(n,s*1.45,1.,0,.09,2.,.6,"fff0d6")
	o.b(n,0,1.95,0,2.9,.07,.07,"ffc968")
	o.b(n,0,.2,0,2.9,.34,.7,"ff9fbe")
	for i in 8:
		var x=-1.2+i*.34
		var c=g.look.colors[i%7]
		o.b(n,x,1.83,0,.03,.2,.03,"c98354")
		o.e(n,x,1.5,0,.26,.5,.5,c)
		o.e(n,x,1.08,0,.3,.6,.6,Color(c).lightened(.2).to_html(false))
	for i in 5:
		for s in [-1,1]:o.e(n,-1.1+i*.55+s*.09,.45,.05,.15,.17,.32,g.look.colors[(i+3)%7])
	# Escenario redondo con espejo y bombitas.
	n=h.group("Pasarela",LUGAR,2.5,1.5)
	g.city.sections.Pasarela=LUGAR+Vector3(0,.055,1.45)
	g.musica.drum(n,0,.1,.1,2.4,.2,"ff8fb7")
	o.b(n,0,1.5,-1.,2.5,2.7,.12,"ffd257")
	for s in [-1,1]:
		for i in 6:o.e(n,s*1.2,.45+i*.45,-.92,.15,.15,.12,"fff6d8")
	for i in 5:o.e(n,-.9+i*.45,2.82,-.92,.15,.15,.12,"fff6d8")
	o.mirrors.add(n,Vector3(0,1.5,-.93),Vector2(2.1,2.4))
	for i in 7:o.star(n,Vector3(1.1*cos(i*.52),.12,.1+1.12*sin(i*.52)),.06).rotation.x=-PI/2
	lamp=SpotLight3D.new()
	n.add_child(lamp)
	lamp.position=Vector3(0,3.2,2.2)
	lamp.rotation.x=-1.
	lamp.spot_range=6.
	lamp.spot_angle=32.
	lamp.hide()

func use(k):
	if k=="Vestidor":
		g.look.enter(g.city.sections.Vestidor)
		return true
	if k!="Pasarela":return false
	before=g.look.outfit.duplicate()
	kept=false
	pose=-1
	applause=0
	wanted=randi()%5
	finale=0.
	worn=""
	flashes.clear()
	g.house.last_room=g.city.sections.Pasarela
	g.house.activity="Desfile"
	g.mora.pose("",0)
	g.mora.position=LUGAR+Vector3(0,.21,.15)
	g.mora.rotation.y=0.
	g.look_at_mora(7.)
	g.yaw=.12
	g.pitch=.24
	lamp.show()
	g.sound.music.volume_db+=3.
	open_card("Desfile")
	return true

func wear(k):
	var base={"bow":false,"glasses":false,"printed":false,"boots":false,"hat":false,"pack":false,"corona":false,"alas":false}
	base.merge(DISFRACES[k],true)
	g.look.outfit=base
	g.look.build_outfit(g.mora,base)
	worn=k
	burst(Vector2(80,26),16)
	g.sound.play("timbre")

func tile(i):return Rect2(2+i*26.2,2,24.8,31)
func pad(i):return Rect2(2+i*31.4,58,30,40)

func toca(p,_id):
	for i in DISFRACES.size():
		if tile(i).has_point(p):wear(DISFRACES.keys()[i]);return
	if Rect2(128,35,30,20).has_point(p) and worn!="":
		# Se lleva puesto el disfraz.
		kept=not kept
		g.sound.play("clic")
		return
	for i in 5:
		if pad(i).has_point(p):strike(i);return

func strike(i):
	pose=i
	swing=1.
	g.sound.play("clic")
	burst(pad(i).get_center(),6)
	flashes.append({"p":Vector2(randf(),randf()),"t":.35})
	if i==wanted and finale<=0.:
		applause+=1
		wanted=(wanted+1+randi()%4)%5
		g.sound.play("timbre")
		for j in 3:flashes.append({"p":Vector2(randf(),randf()),"t":.3+j*.12})
		if applause>=8:
			applause=0
			finale=4.
			g.world.fun=1.
			for j in 10:burst(Vector2(randf()*160,randf()*50),8)

func late(dt):
	swing=maxf(0.,swing-dt*1.1)
	if finale>0.:
		finale=maxf(0.,finale-dt)
		if fmod(finale,.8)<dt:strike(randi()%5)
	for i in range(flashes.size()-1,-1,-1):
		flashes[i].t-=dt
		if flashes[i].t<=0.:flashes.remove_at(i)
	lamp.light_energy=1.2+2.*float(not flashes.is_empty())
	lamp.light_color=Color.from_hsv(fmod(clock*.12,1.),.25,1.)
	var m=g.mora
	var u=sin(PI*swing)
	m.rotation.y=0.
	m.body.rotation.x=0.
	m.position.y=.265
	match pose:
		0:m.limbs[1].rotation.z=2.5*u;m.limbs[1].rotation.x=.3*sin(clock*14.)*u
		1:m.rotation.y=TAU*smoothstep(0.,1.,1.-swing) if swing>0. else 0.
		2:
			m.position.y+=.55*u
			for i in 2:m.limbs[i].rotation.z=(1 if i else -1)*2.2*u
		3:
			m.body.rotation.x=.55*u
			for i in 2:m.limbs[i].rotation.z=(1 if i else -1)*.9*u
		4:
			for i in 2:m.limbs[i].rotation.z=(1 if i else -1)*2.75*u
			m.body.rotation.z=.12*sin(clock*6.)*u

func closed():
	lamp.hide()
	g.mora.body.rotation.x=0.
	if not kept:g.look.outfit=before
	g.bow=g.look.outfit.bow
	g.style()
	if g.house.activity=="Desfile":g.house.end_action()
	g.autofocus()

func pinta():
	for i in DISFRACES.size():
		var r=tile(i)
		var k=DISFRACES.keys()[i]
		var d=DISFRACES[k]
		rect(r.position.x,r.position.y,r.size.x,r.size.y,"ffd257" if worn==k else "eadffb",4,worn==k)
		doll(r.get_center()+Vector2(0,-1),d)
	# Público con la pose que pide.
	for i in 6:
		var p=Vector2(12+i*19,53-1.6*absf(sin(clock*(3.+finale)+i)))
		dot(p+Vector2(0,5),5.,["ff8fb7","8fd3b6","ffd257","9fb8ff","ff9d6b","c9a9ec"][i])
		dot(p,4.6,["e7a170","bb714d","ffcf98","8c513b","d88b60","f1bc80"][i])
		dot(p+Vector2(0,-2.4),4.4,["3a2433","6a3f2a","2f2a4a","5a3168","3a2433","a5532f"][i],.6)
		for s in [-1,1]:dot(p+Vector2(s*1.7,.8),.6,"3a2433")
	if worn!="":
		rect(128,35,30,20,"b9f2d2" if kept else "fff0d6",5,true)
		heart(Vector2(143,44.5),6. if kept else 4.6,"ff5f86" if kept else "e3cfe8")
	for i in 5:
		var r=pad(i)
		var on=i==wanted and finale<=0.
		rect(r.position.x,r.position.y,r.size.x,r.size.y,COL[i] if on or finale>0. else Color(COL[i]).lerp(Color("ffffff"),.55),6,on)
		sketch(i,r.get_center()+Vector2(0,-1-(1.6*sin(clock*6.) if on else 0.)))
	for i in 8:star(Vector2(8+i*15,35.5),2.6,"ffbe4d" if i<applause or finale>0. else "e6d7f7")
	for f in flashes:
		var q=Vector2(size.x*f.p.x,card.position.y*f.p.y)
		draw_circle(q,70.*f.t*2.,Color(1,1,1,f.t*1.6),true,-1.,true)

const COL=["ff9fbe","ffd257","8fd86f","6fd0ff","c9a9ec"]
func heart(p,r,c):
	for s in [-1,1]:dot(p+Vector2(s*r*.5,-r*.25),r*.58,c)
	poly([p+Vector2(-r*1.02,0),p+Vector2(r*1.02,0),p+Vector2(0,r*1.15)],c)
func doll(p,d):
	var c=g.look.colors[d.primary]
	var trim=g.look.colors[d.trim]
	if d.get("alas",false):
		for s in [-1,1]:dot(p+Vector2(s*7,3),5.4,trim)
	if d.kind==6:poly([p+Vector2(-4,1),p+Vector2(4,1),p+Vector2(9,13),p+Vector2(-9,13)],trim)
	poly([p+Vector2(-3,1),p+Vector2(3,1),p+Vector2(7,11),p+Vector2(-7,11)],c)
	if d.kind==5:dot(p+Vector2(0,9),8.,trim,.4)
	for q in [[4.,-10.5,2.8],[7.,-8.,2.8],[8.,-4.5,2.3]]:dot(p+Vector2(q[0],q[1]),q[2],g.vida.hair_color())
	dot(p+Vector2(0,-4.4),6.6,g.vida.hair_color())
	dot(p+Vector2(0,-3.4),5.4,g.vida.skin_color())
	for s in [-1,1]:dot(p+Vector2(s*2.1,-3),.8,"3a2433")
	if d.get("corona",false):poly([p+Vector2(-4,-8),p+Vector2(-4.4,-13),p+Vector2(-2,-10.6),p+Vector2(0,-14),p+Vector2(2,-10.6),p+Vector2(4.4,-13),p+Vector2(4,-8)],"ffcf3f")
	if d.get("hat",false):
		dot(p+Vector2(0,-8.4),8.,trim,.28)
		dot(p+Vector2(0,-10.4),4.6,c,.8)
	if d.get("bow",false):for s in [-1,1]:dot(p+Vector2(s*2.4,-10.6),2.4,"ff5f86",.7)
func sketch(i,p):
	var arms=[[Vector2(-7,6),Vector2(8,-9)],[Vector2(-8,1),Vector2(8,1)],[Vector2(-8,-8),Vector2(8,-8)],[Vector2(-7,8),Vector2(7,8)],[Vector2(-2.6,-14),Vector2(2.6,-14)]][i]
	if i==4:
		line(p+Vector2(-3,2),p+Vector2(-8,-7),"ffffff",2.6);line(p+Vector2(-8,-7),p+arms[0],"ffffff",2.6)
		line(p+Vector2(3,2),p+Vector2(8,-7),"ffffff",2.6);line(p+Vector2(8,-7),p+arms[1],"ffffff",2.6)
	else:for a in arms:line(p+Vector2(0,1),p+a,"ffffff",2.8)
	line(p+Vector2(0,0),p+Vector2(0,8),"ffffff",3.6)
	for s in [-1,1]:line(p+Vector2(0,8),p+Vector2(s*4,15 if i!=2 else 12),"ffffff",2.8)
	dot(p+Vector2(0 if i!=3 else 3,-4),4.6,"ffffff")
	if i==1:draw_arc(at(p+Vector2(0,5)),11*unit,.3,PI-.3,20,Color(1,1,1,.9),1.4*unit,true)
