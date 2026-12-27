extends "res://tarjeta.gd"
# Estudio de música: cada instrumento suena de verdad, con varios dedos a la vez.
# Modo libre, o una canción que espera a que Mora toque la nota que brilla.
const INSTRUMENTOS={"Piano":"piano","Xilófono":"xilo","Guitarra":"cuerda","Batería":"bateria","Micrófono":"coro"}
const COLORES=["ff6f86","ff9d5c","ffd257","8fd86f","4fc9b8","5fa8f5","9a7cf0","f07cc8"]
const DO=[0,2,4,5,7,9,11,12]
const SOL=[-5,-3,-1,0,2,4,5,7]
const TAMBOR=["bombo","caja","platillo","tom","bombo","choque"]
const CANCIONES={
	"Estrellita":{"escala":DO,"notas":[0,0,4,4,5,5,4,3,3,2,2,1,1,0,4,4,3,3,2,2,1,4,4,3,3,2,2,1,0,0,4,4,5,5,4,3,3,2,2,1,1,0],"letra":"Es tre lli ta dón de estás me pre gun to qué se rás"},
	"Martinillo":{"escala":DO,"notas":[0,1,2,0,0,1,2,0,2,3,4,2,3,4,4,5,4,3,2,0,4,5,4,3,2,0,0,4,0,0,4,0],"letra":"Mar ti ni llo mar ti ni llo dón de es tá dón de es tá to ca la cam pa na to ca la cam pa na din don dan din don dan"},
	"Que los cumplas":{"escala":SOL,"notas":[0,0,1,0,3,2,0,0,1,0,4,3,0,0,7,5,3,2,1,6,6,5,3,4,3],"letra":"Que los cum plas fe liz que los cum plas fe liz que los cum plas que ri da que los cum plas fe liz"}}
const RITMOS={"Rock":[0,2,1,2,0,2,1,2,0,2,1,2,0,0,1,5],"Cumbia":[0,2,2,1,0,2,2,1,3,2,2,1,3,3,3,5]}
# Distancia de Mora al instrumento, hacia dónde mira y desde dónde se la ve.
const LUGARES={"Piano":[.92,PI,-1.95],"Batería":[-.95,0.,.3],"Micrófono":[-.6,0.,.3],"Guitarra":[.95,0.,.3],"Xilófono":[-.85,0.,.3]}
var guitar
var instrument=""
var song=""
var index=0
var glow=[]
var learned=[]
var party=0.
var hit=0.
var side=0
var lamp
var stars=0
func setup(game):g=game

func build():
	var o=g.house
	var loft=o.loft
	var n=o.station("Piano",27.6,-5.4,2.3,1.3,1.35)
	o.b(n,0,.95,-.18,2.2,1.1,.62,"9a7cf0")
	o.b(n,0,1.52,-.18,2.34,.1,.76,"7a5cd0")
	o.b(n,0,.78,.3,2.2,.16,.56,"7a5cd0")
	for i in 14:o.b(n,-.98+i*.15,.88,.34,.136,.06,.42,"fffaf0")
	for i in 13:
		if i%7 not in [2,6]:o.b(n,-.905+i*.15,.93,.24,.08,.07,.24,"3a2350")
	for s in [-1,1]:o.b(n,s*1.02,.36,.42,.12,.72,.12,"7a5cd0")
	o.b(n,0,1.18,.15,.9,.34,.03,"fff6e2").rotation.x=-.2
	o.star(n,Vector3(-.8,1.22,.14),.09)
	n=o.station("Batería",27.4,-10.2,2.2,1.3,1.4)
	var bass=o.node(n,0,.5,0)
	bass.rotation.x=PI/2
	drum(bass,0,0,0,.92,.5,"ff6f86")
	o.star(n,Vector3(0,.5,.27),.15)
	drum(n,-.5,.98,.1,.5,.26,"ffd257")
	drum(n,.5,.98,.1,.5,.26,"4fc9b8")
	drum(n,-.92,.6,.34,.56,.3,"5fa8f5")
	for s in [-1,1]:
		o.b(n,s*.98,.75,-.3,.05,1.5,.05,"c7cfdf")
		o.e(n,s*.98,1.5,-.3,.78,.06,.78,"ffd982").rotation.z=s*.16
	n=o.station("Guitarra",24.9,-10.6,.7,.7,1.2)
	o.b(n,0,.08,0,.6,.1,.5,"5a3568")
	var body=o.node(n,0,.62,0)
	body.rotation.x=-.12
	guitar=body
	o.e(body,0,-.08,0,.78,.72,.2,"ff9d5c")
	o.e(body,0,.3,0,.6,.52,.2,"ff9d5c")
	o.e(body,0,.08,.09,.24,.24,.05,"5a3168")
	o.b(body,0,.86,.05,.13,.98,.09,"8a4f36")
	o.b(body,0,1.42,.05,.24,.26,.09,"5a3168")
	for i in 4:o.b(body,-.045+i*.03,.6,.11,.008,1.4,.01,"fff6e2")
	n=o.station("Micrófono",25.,-6.6,.9,.9,1.2)
	drum(n,0,.09,0,1.2,.18,"f07cc8")
	o.b(n,-.3,.55,0,.05,.9,.05,"c7cfdf")
	o.b(n,-.17,1.,-.05,.32,.04,.04,"c7cfdf").rotation.z=.2
	o.e(n,0,1.03,-.1,.15,.15,.2,"5a3168")
	o.e(n,0,1.03,-.2,.17,.17,.15,"b8c4dc")
	n=o.station("Xilófono",20.4,-1.4,1.57,.87,1.14)
	for s in [-1,1]:o.b(n,0,.4,s*.27,1.56,.14,.13,"9b6350")
	for i in 7:o.toys.append(o.b(n,(i-3)*.217,.51,0,.19,.07,.94-i*.067,["ff7282","ff9c54","ffd755","7fc862","57b8cc","9b87d3","e883bd"][i]))
	for s in [-1,1]:o.b(n,s*.7,.2,0,.12,.4,.6,"9b6350")
	lamp=OmniLight3D.new()
	loft.add_child(lamp)
	lamp.position=Vector3(25.5,2.9,-6.5)
	lamp.omni_range=7.
	lamp.hide()

func drum(parent,x,y,z,wide,high,c):
	for part in [[wide,high,c],[wide*.94,high+.02,"fffaf0"]]:
		var m=MeshInstance3D.new()
		m.mesh=CylinderMesh.new()
		m.mesh.top_radius=part[0]*.5
		m.mesh.bottom_radius=part[0]*.5
		m.mesh.height=part[1]
		m.mesh.radial_segments=20
		m.position=Vector3(x,y,z)
		m.material_override=g.home.paint(part[2])
		parent.add_child(m)

func use(k):
	if k not in INSTRUMENTOS:return false
	instrument=k
	song=""
	index=0
	var o=g.house
	o.last_room=o.goals[k]
	o.activity="Música"
	var s=o.stations[k].global_position
	g.mora.pose("",0)
	# Mora queda del lado donde se toca y la cámara busca su cara.
	var place=LUGARES[k]
	g.mora.position=s+Vector3(0,.055,place[0])
	g.mora.rotation.y=place[1]
	g.look_at_mora(6.6)
	g.yaw=place[2]
	g.pitch=.34
	if k in ["Piano","Batería"]:g.radius=8.
	if k=="Guitarra":
		guitar.reparent(g.mora,false)
		guitar.position=Vector3(.04,.79,.31)
		guitar.rotation=Vector3(0,0,1.15)
		guitar.scale=Vector3.ONE*.62
	g.sound.music.volume_db-=18.
	g.sight.keep=o.stations[k]
	g.sound.instrument(INSTRUMENTOS[k])
	glow.resize(8)
	glow.fill(0.)
	open_card(k)
	return true

# Desde la compu: suena igual, pero Mora se queda donde está.
func virtual(k):
	instrument=k
	song=""
	index=0
	g.sound.instrument(INSTRUMENTOS[k])
	glow.resize(8)
	glow.fill(0.)
	g.sound.music.volume_db-=18.
	open_card(k)

func pads():return {"bateria":6,"cuerda":6}.get(INSTRUMENTOS[instrument],8)
func songs():
	if INSTRUMENTOS[instrument]=="bateria":return RITMOS.keys()
	return CANCIONES.keys().filter(func(k):return CANCIONES[k].notas.max()<pads())
func notes():return RITMOS[song] if RITMOS.has(song) else CANCIONES[song].notas
func scale_now():return CANCIONES[song].escala if CANCIONES.has(song) else DO

func pad_rect(i):
	match INSTRUMENTOS[instrument]:
		"bateria":return Rect2(6+(i%3)*50,24+floori(i/3.)*38,48,36)
		"cuerda":return Rect2(4,25+i*12.2,152,11)
		"xilo":return Rect2(3+i*19.4,24+i*2.6,18,74-i*5.2)
	return Rect2(3+i*19.4,24,18,74)

func pad_at(p):
	for i in pads():
		if pad_rect(i).grow(.8).has_point(p):return i
	return -1

func toca(p,_id):
	if p.y<21.:
		var list=[""]+songs()
		var w=156./list.size()
		var i=clampi(int((p.x-2)/w),0,list.size()-1)
		song=list[i]
		index=0
		g.sound.play("clic")
		return
	var i=pad_at(p)
	if i>=0:strike(i)

func arrastra(p,id):
	# Deslizar toca cada tecla o cuerda por la que pasa.
	var i=pad_at(p)
	if i>=0 and i!=pad_at(fingers[id]):strike(i)

func strike(i):
	glow[i]=1.
	hit=1.
	side=1-side
	var kind=INSTRUMENTOS[instrument]
	if kind=="bateria":g.sound.note(TAMBOR[i],1.)
	else:g.sound.note(kind,pow(2.,(scale_now()[i]+(-5 if kind=="cuerda" else 0))/12.))
	var r=pad_rect(i)
	if song!="" and i==notes()[index]:
		index+=1
		burst(r.get_center(),6)
		if index>=notes().size():
			if song not in learned:learned.append(song)
			index=0
			party=4.
			g.world.fun=1.
			g.sound.play("timbre")
			for j in 8:burst(Vector2(randf()*160,randf_range(10,60)),8)
			g.save()
	elif song=="":burst(r.get_center(),2)

func late(dt):
	for i in glow.size():glow[i]=maxf(0.,glow[i]-dt*3.)
	hit=maxf(0.,hit-dt*4.)
	party=maxf(0.,party-dt)
	var m=g.mora
	match instrument:
		"Micrófono":
			m.limbs[1].rotation.x=-2.1
			m.limbs[0].rotation.z=-.9*hit-(1.2*absf(sin(clock*5.)) if party>0. else 0.)
			m.head.rotation.x=-.18*hit
		"Guitarra":
			m.limbs[0].rotation.x=-1.
			m.limbs[1].rotation.x=-.85+.5*hit
		_:
			for i in 2:m.limbs[i].rotation.x=-1.15-(.45*hit if i==side else 0.)
	m.body.rotation.z=.08*sin(clock*4.)*(1. if hit>0. or party>0. else .3)
	if party>0.:m.body.position.y+=.12*absf(sin(clock*8.))

func closed():
	party=0.
	if guitar.get_parent()==g.mora:
		guitar.reparent(g.house.stations.Guitarra,false)
		guitar.position=Vector3(0,.62,0)
		guitar.rotation=Vector3(-.12,0,0)
		guitar.scale=Vector3.ONE
	g.sound.levels(g.tune,g.fx,g.rain)
	if g.house.activity=="Música":g.house.end_action()
	g.autofocus()

func tick(_dt):
	lamp.visible=active()
	if not lamp.visible:return
	lamp.light_color=Color.from_hsv(fmod(clock*(.5 if party>0. else .08),1.),.55,1.)
	lamp.light_energy=.35+.35*hit+(.3 if party>0. else 0.)

func pinta():
	var list=[""]+songs()
	var w=156./list.size()
	for i in list.size():
		var on=list[i]==song
		rect(2+i*w,2,w-2,16,"ffd257" if on else "eadffb",5,on)
		if list[i]=="":
			for j in 3:dot(Vector2(2+(i+.5)*w-6+j*5,12-(j%2)*3),1.9,"6a3f8c")
		else:
			text(list[i],Vector2(2+(i+.5)*w-1,10),minf(5.6,w*1.7/maxi(6,list[i].length())))
			if list[i] in learned:star(Vector2(2+(i+1)*w-5,4),3.4,"ffbe4d")
	var next=notes()[index] if song!="" else -1
	var kind=INSTRUMENTOS[instrument]
	for i in pads():
		var r=pad_rect(i)
		var c=Color(COLORES[i]).lightened(.45*glow[i])
		if next>=0 and i!=next:c=c.lerp(Color("eee4f6"),.55)
		match kind:
			"bateria":
				ring(r.get_center(),16.5-1.5*glow[i],c,1.)
				dot(r.get_center(),12.,Color("fffaf0") if i not in [2,5] else Color("ffe9a8"))
				dot(r.get_center(),4.+5.*glow[i],Color(c,.6))
			"cuerda":
				rect(r.position.x,r.position.y,r.size.x,r.size.y,Color(c,.35),4)
				var y=r.get_center().y+1.8*glow[i]*sin(clock*70.)
				line(Vector2(r.position.x+4,r.get_center().y),Vector2(80,y),c.darkened(.15),1.7-.15*i)
				line(Vector2(80,y),Vector2(r.end.x-4,r.get_center().y),c.darkened(.15),1.7-.15*i)
			"coro":
				var p=Vector2(r.get_center().x,60-6*(i%2))
				rect(r.position.x,r.position.y,r.size.x,r.size.y,Color(c,.3),5)
				for s in [-1,1]:dot(p+Vector2(s*5,-6),2.7,c)
				ring(p,7.2,c)
				for s in [-1,1]:dot(p+Vector2(s*2.6,-1.4),.95,"3a2433")
				dot(p+Vector2(0,3),1.+2.2*glow[i],"8c3550")
			_:
				rect(r.position.x,r.position.y+1.5*glow[i],r.size.x,r.size.y,c,4,true)
				dot(Vector2(r.get_center().x,r.end.y-8),3.,Color(1,1,1,.6))
				if kind=="xilo":
					for y in [r.position.y+5,r.end.y-16]:dot(Vector2(r.get_center().x,y),1.4,"5a3168")
	if next>=0:
		var p=pad_rect(next).get_center()+Vector2(0,-6+2.*sin(clock*6.))
		star(p,6.4,"5a3168")
		star(p,5.2,"fff27a")
		if CANCIONES.has(song):
			var words=CANCIONES[song].letra.split(" ")
			var at_word=index%words.size()
			var from=maxi(0,at_word-1)
			for j in mini(4,words.size()-from):
				text(words[from+j],Vector2(80+(from+j-at_word)*26,20.5),7.4 if from+j==at_word else 5.,"ff5f86" if from+j==at_word else "b7a3cc")

func save():return learned
func restore(d):
	learned.clear()
	if d is Array:
		for k in d:
			if (k in CANCIONES or k in RITMOS) and k not in learned:learned.append(k)
