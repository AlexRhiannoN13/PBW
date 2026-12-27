extends Node3D
# Coordinates of the stair landings and the finished upper floor.
const Y=4.12
const FOOT=Vector3(15.7,.055,4.5)
const TOP=Vector3(9.6,Y+.055,4.5)
const BED_HOME=Vector3(-3.4,.055,-9.37)
var BED_EXIT:
	get:return g.furniture.at("Cama",BED_HOME)
var g
var h
var w
var loft
var entrance=preload("res://entrada.gd").new()
var mirrors=preload("res://espejo.gd").new()
var shell
var dumbbells=[]
var weights
var lift=0.
var stairs
var on_steps=false

func walk_stairs(p):
	if climbing:return false
	if not on_steps:
		if upper:
			if p.z<=2.8 or abs(p.x-9.6)>.43:return false
		elif abs(p.z-4.5)>.43 or p.x>15.61 or g.mora.position.x<15.55:return false
		on_steps=true
		pending=""
	if p.z>4.94 or p.x<9.16:return true
	if p.z<4.06 and p.x>10.03:return true
	var progress=clampf((15.41-p.x)/5.16,0.,1.)
	p.y=.055+Y*progress
	g.mora.position=p
	if p.z<=2.8 or p.x>=15.62:
		upper=p.z<=2.8
		on_steps=false
	return true

var upper=false
var climbing=false
var pending=""
var stations={}
var goals={}
var graph=AStarGrid2D.new()
var activity=""
var clock=0.
var rest_mix=0.
var bed_color=0
var chair
var typing
var monitor
var crank
var belt=[]
var ball
var floatie
var ride=false
var wet=0.
var waves=[]
var foam=[]
var sway=[]
var solids=[]
var accent=["f992ac","7acdc3","f9c762","9086d6","e27b64"]
var linen=[]
var screen
var roof
var next_key=0.
var last_room=null
var patio_lights=[]

func b(n,x,y,z,a,d,f,c):return h.box(n,x,y,z,a,d,f,c)
func e(n,x,y,z,a,d,f,c):return h.pod(n,x,y,z,a,d,f,c)
func node(n,x,y,z):return w.group(n,x,y,z)
func hoop(n,p,r,t,c):
	var m=MeshInstance3D.new()
	m.mesh=TorusMesh.new()
	m.mesh.inner_radius=r-t
	m.mesh.outer_radius=r+t
	m.mesh.rings=28
	m.mesh.ring_segments=10
	m.material_override=h.paint(c,.3)
	m.position=p
	n.add_child(m)
	return m

func setup(game):
	g=game
	h=g.home
	w=g.world
	bedroom()
	kitchen()
	yard()
	architecture()
	upstairs()
	details()
	entrance.install(g)
	for a in [g.mora,g.luma]:a.rebuild()

func bear(n,p,s):
	var root=node(n,p.x,p.y,p.z)
	root.scale=Vector3.ONE*s
	e(root,0,.28,0,.52,.61,.46,"bd7951")
	e(root,0,.65,0,.65,.57,.56,"dc9464")
	for sign_x in [-1,1]:
		e(root,.24*sign_x,.87,0,.23,.23,.15,"ba714d")
		e(root,.24*sign_x,.87,.06,.15,.15,.06,"ffb795")
		e(root,.135*sign_x,.69,.249,.064,.089,.058,"3c2339")
		e(root,.21*sign_x,.12,.15,.24,.25,.26,"edb481")
		e(root,.26*sign_x,.35,0,.16,.3,.19,"c3805a").rotation.z=sign_x*.5
	e(root,0,.57,.259,.3,.18,.11,"ffdda4")
	e(root,0,.61,.31,.09,.063,.04,"4c2940")
	return root

func shelf(n,x,y,z):
	b(n,x,y,z,2.28,.11,.51,"b86d4e")
	for s in [-1,1]:b(n,x+s*.87,y-.17,z,.11,.26,.36,"ffe0b1")
	for i in 6:
		var height=.34+.16*cos(i*4.)+.12
		b(n,x-.94+i*.17,y+.06+height*.5,z,.15,height,.33,accent[i%5])
		b(n,x-.94+i*.17,y+.19,z+.17,.15,.045,.02,"fff6d9")
	bear(n,Vector3(x+.64,y+.06,z),.83)

func star(n,p,s):
	var core=node(n,p.x,p.y,p.z)
	for i in 5:
		var a=i*TAU/5.
		e(core,-sin(a)*s,cos(a)*s,0,s*1.3,s*2.2,.09,"ffce56").rotation.z=a
	e(core,0,0,.015,s*2.1,s*2.1,.1,"ffe37c")
	return core

func bedroom():
	var bed=h.items.Cama
	# Bed mesh has local mattress height .68, inherited scale 1.16.
	e(bed,0,.729,-.59,1.39,.18,.68,"fff4df")
	for s in [-1,1]:
		e(bed,s*.54,.789,-.61,.38,.29,.53,"ffc5cc")
		b(bed,s*.79,.49,.98,.13,.92,.12,"ffc79c")
		e(bed,s*.79,.98,.98,.19,.19,.19,"ffcf74")
	star(bed,Vector3(0,1.25,-.955),.122)
	var quilt=g.decor.blankets
	quilt.scale=Vector3(1.73,.23,1.31)
	for i in 6:
		var q=e(bed,(i-2.5)*.268,.79,.32,.46,.15,1.25,"ff99b9")
		linen.append(q)
	for i in 5:
		linen.append(e(bed,(i-2)*.27,.85,.27,.095,.04,.096,"fff2b6"))
	shelf(h.wall,2.93,2.56,-2.87)
	for i in 9:
		var x=i*.96-3.84
		var drop=.32+.23*cos(i*1.6)
		b(h.wall,x,3.72-drop*.5,-2.7,.019,drop,.019,"bc7659")
		star(h.wall,Vector3(x,3.66-drop,-2.7),.078)
	for s in [-1,1]:
		b(h.wall,s*1.49,2.39,-2.78,.094,1.88,.09,"fff2d7")
		for i in 3:
			var hang=e(h.wall,s*(1.42+i*.137),2.33,-2.68,.28,2.17,.22,["df658e","ff93b3","f87994"][i])
			hang.rotation.z=-s*.10
		e(h.wall,s*1.64,2.01,-2.56,.58,.13,.2,"ffcb62")
	for i in 7:
		e(h.wall,-.91+i*.29,1.36,-2.81,.26,.24,.27,"619d74")
		e(h.wall,-.91+i*.29,1.52+.09*sin(i),-2.78,.19,.2,.18,accent[i%5])
	b(h.wall,0,1.22,-2.84,2.51,.19,.44,"ffd298")
	var rug=node(self,0,.047,.52)
	for i in 24:
		var a=i*TAU/24.
		e(rug,1.98*cos(a),0,1.41*sin(a),.57,.022,.51,"ffd9a8")
	bear(h.items.Dibujo,Vector3(-.74,.86,.04),.56)
	for i in 4:
		b(h.items.Dibujo,.64,.85+i*.067,.21,.5,.062,.33,accent[i])
	# Add visible grain to the boards, with a shared shader.
	var timber=Shader.new()
	timber.code="""shader_type spatial;
	varying vec3 wp;
	void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
	void fragment(){
	vec2 p=wp.xz;
	float f=sin(p.y*84.+sin(p.x*3.+p.y*7.)*1.7+sin(p.x*8.+p.y*15.)*.5);
	float tone=fract(sin(floor(p.y*2.5)*143.)*453.);
	ALBEDO=mix(vec3(.64,.32,.16),vec3(.96,.62,.35),.42+tone*.36+.058*f);
	ROUGHNESS=.73;}"""
	var mat=ShaderMaterial.new()
	mat.shader=timber
	for n in h.get_children():
		if n is MeshInstance3D and is_equal_approx(n.scale.x,2.994):n.material_override=mat

func kitchen():
	chair=node(self,8.2,0,-6.91)
	for x in [-1,1]:
		for z in [-1,1]:b(chair,x*.25,.26,z*.23,.083,.51,.083,"96654e")
	e(chair,0,.54,0,.82,.19,.76,"f09884")
	e(chair,0,.86,.32,.79,.69,.16,"f5b08a")
	var pc=h.items.Compu
	typing=node(pc,0,1.51,-.186)
	b(typing,0,0,.041,1.13,.68,.03,"fff4e0")
	for i in 4:b(typing,-.18,.206-i*.117,.067,.63,.056,.012,accent[i])
	monitor=b(typing,-.47,-.24,.071,.024,.083,.014,"725975")
	typing.hide()
	g.city.sections.Compu=Vector3(8.2,0,-6.31)
	var table=h.items.Comedor
	for s in [-1,1]:
		var p=Vector3(s*.73,.93,0)
		e(table,p.x,p.y,0,.53,.065,.53,"fffbeb")
		hoop(table,p+Vector3.UP*.033,.21,.013,"59bcb1")
		b(table,p.x+s*.31,.948,0,.042,.03,.35,"b9d1dc")
		e(table,p.x+s*.31,.95,-.16,.096,.044,.13,"d8e4eb")
		e(table,p.x,1.06,-.4,.21,.33,.2,"f1c778")
		hoop(table,Vector3(p.x,1.205,-.4),.078,.018,"fff5cd")
	for i in 9:
		var drop=e(h.items.Bacha,0,1.2,0,.115,.1,.115,"e5fdff")
		drop.hide()
		foam.append(drop)
	for i in 4:
		var jar=node(h.items.Tabla,-.76+i*.32,1.1,-.4)
		b(jar,0,.16,0,.26,.32,.24,accent[i])
		b(jar,0,.34,0,.27,.06,.25,"96614b")
		e(jar,0,.17,.122,.17,.13,.024,"fff5db")

func bed_tick(dt):
	var asleep=g.rest and not g.sitting
	var waking=rest_mix>0 and not asleep
	rest_mix=move_toward(rest_mix,1. if asleep else 0.,dt*1.02)
	if waking and rest_mix==0:
		g.mora.position=BED_EXIT
		if not g.mora.path.is_empty():g.mora.go(g.mora.path[-1],g.mora.speed>3.)
	var u=smoothstep(0.,.77,rest_mix)
	var cover=smoothstep(.56,1.,rest_mix)
	var q=g.decor.blankets
	q.position=Vector3(0,.74+.192*cover,.45-.165*cover)
	for i in linen.size():
		var n=linen[i]
		n.position.z=q.position.z+.066
		n.position.y=q.position.y+.036+.102*cover*cos(n.position.x*2.3)+.01*cover*sin(g.time*3)
		if i<6:n.material_override=q.material_override
		else:n.position.y+=.089
	if rest_mix>0:
		var m=g.mora
		var target=h.items.Cama.to_global(Vector3(0,.68,.09))
		m.position=BED_EXIT.lerp(target,u)
		m.body.rotation=Vector3(-PI*.5*u,0,0)
		m.body.position=Vector3(0,lerpf(m.base.y,.235,u)+.009*sin(g.time*3),0)
		m.head.rotation.x=-.18*u
		m.eyes.scale.y=lerpf(1.,.06,smoothstep(.47,.88,rest_mix))
		m.rotation.y=g.furniture.turn("Cama",0.)
		for i in 2:m.limbs[i].rotation.x=-.52*sin(PI*u)
		if rest_mix==1.:g.world.energy=minf(1.,g.world.energy+dt*.054)

func work(dt):
	# En el gimnasio Mora se mueve al ritmo del dedo.
	clock+=dt*(g.chef.effort*1.35 if training() else 1.)
	var m=g.mora
	typing.visible=activity=="Compu"
	if typing.visible:
		monitor.position.x=-.48+fmod(clock*.83,.97)
		monitor.visible=sin(clock*13)>-.55
		for i in 2:
			m.limbs[i].rotation.x=-1.68+.095*sin(clock*17+i*PI)
			m.limbs[i].rotation.z=-.39 if i==0 else .1*sin(clock*5+i)
		m.head.rotation.x=.1+.07*cos(clock*3)
		if clock>next_key:
			g.sound.play("tecla")
			next_key=clock+.21
		if clock>5.:
			end_action()
			g.vida.games.desktop()
	for i in foam.size():
		var f=foam[i]
		f.visible=g.rooms.flow>0
		if f.visible:f.position=Vector3(.34*cos(i*5),1.14+fmod(clock*.45+i*.17,.39),.2*sin(i*3))

func architecture():
	# Replace the middle pair of roofs with a full floor and a balcony.
	for i in range(4):
		for child in w.canopy[i].get_children():
			if child.position.y>4:child.hide()
	shell=node(self,6.,Y,0)
	shell.set_meta("oclusion","unidad")
	roof=node(shell,0,3.6,0)
	for j in range(-1,3):
		var x=j*12.-6.
		var c=["ffc2b4","94cfce","ffdcab","debee0"][j]
		h.finish_part(b(shell,x,1.72,3.2,11.99,3.44,.17,c),"Fachada")
		h.finish_part(b(shell,x,1.72,-12.8,12.,3.44,.17,c),"Fachada")
		for s in [-1,1]:
			var win=node(shell,x+s*2.36,1.74,3.34)
			b(win,0,0,0,2.82,2.26,.15,"fff2d1")
			for a in [-1,1]:
				b(win,a*1.66,0,.02,.49,2.22,.15,"506e8e")
				for i in 7:b(win,a*1.66,i*.28-.84,.11,.41,.086,.07,"92a7be")
				for t in [-1,1]:b(win,.65*a,.51*t,.09,1.21,.95,.05,"ffda86")
			b(win,0,-1.12,.19,3,.23,.47,"e29774")
			for i in 10:e(win,i*.27-1.2,-.91,.24,.32,.34,.31,accent[i%5])
		for s in [-1,1]:
			var slope=node(roof,x,1.82,-4.8+s*4.11)
			slope.rotation.x=s*.37
			h.finish_part(b(slope,0,0,0,12.07,.21,9.06,"535f89"),"Techo")
			for i in 22:h.finish_part(b(slope,0,.134,i*.412-4.32,12.07,.082,.118,"7988af"),"Techo")
			b(slope,0,-.06,s*4.53,12.12,.32,.13,"ffedcb")
	b(shell,0,0,3.24,48.22,.25,.38,"fff5df")
	b(shell,4.8,1.55,3.38,1.59,3.07,.12,"fff4ce")
	b(shell,4.8,1.47,3.48,1.37,2.91,.1,"4d9b9b")
	b(shell,4.8,1.98,3.56,1.09,1.21,.06,"ffe7b2")
	e(shell,5.28,1.22,3.61,.12,.14,.15,"ffcb6a")
	# Projecting gable with a round attic window.
	for i in 14:
		b(shell,-4.8,3.42+i*.155,3.44,5.91-i*.41,.158,.58,"f4ad94")
	for s in [-1,1]:
		b(shell,-4.8+s*1.52,4.55,3.47,3.96,.21,1.69,"56688a").rotation.z=-.65*s
		b(shell,-4.8+s*1.52,4.47,4.33,3.96,.17,.17,"fff3d3").rotation.z=-.65*s
	e(shell,-4.8,4.19,3.79,1.32,1.32,.15,"ffe6a1")
	hoop(shell,Vector3(-4.8,4.19,3.91),.645,.082,"fff5d4").rotation.x=PI/2
	b(shell,-4.8,4.19,3.95,.09,1.29,.08,"fff5dd")
	b(shell,-4.8,4.19,3.95,1.28,.09,.08,"fff5dd")
	for i in 2:
		var light=OmniLight3D.new()
		shell.add_child(light)
		light.position=Vector3(i*9.6-4.8,1.9,4.4)
		light.light_color=Color("ffba72")
		light.omni_range=5.2
		patio_lights.append(light)
	for s in [-1,1]:
		h.finish_part(b(shell,s*24.,1.78,-4.8,.18,3.58,16.12,"f7cdad"),"Fachada")
		for i in 15:b(roof,s*24.,.24*i,-4.8,.2,.25,16.05-i*1.07,"fff1d3")
	# Front stair, approached from the kitchen side of the garden.
	stairs=node(self,0,0,0)
	h.items["Escalera"]=stairs
	g.city.sections["Escalera"]=FOOT
	w.solid(13.15,4.5,4.05,1.44)
	for i in 18:
		var x=15.12-i*.287
		var y=Y*(i+1)/18.
		b(stairs,x,y-.118,4.5,.295,.233,1.52,"ffd8ad")
		b(stairs,x,y-.038,4.5,.33,.073,1.6,"ac694b")
		if i%2==0:b(stairs,x,y+.44,5.23,.076,.93,.08,"fff1ce")
	b(stairs,12.68,3.06,5.23,6.6,.13,.14,"a75f4b").rotation.z=-.674
	b(stairs,9.52,Y-.12,4.16,1.39,.23,2.28,"b87f60")
	for i in 5:b(stairs,8.87,Y+.39,3.41+i*.42,.09,.94,.08,"ffe4bc")
	b(stairs,8.87,Y+.9,4.2,.14,.13,1.97,"9b6144")
	for i in 7:
		var n=node(stairs,10.7+i*.69,1.24,5.32)
		e(n,0,0,0,.14,.19,.16,"ffd481")
		n.position.y=4.4-i*.54
	for s in [-1,1]:
		var wing=node(w.canopy[1],s*4.36,0,.66)
		b(wing,0,1.91,0,.24,3.82,.26,"fff6d9")
		b(wing,0,.4,0,.47,.8,.49,"d1846c")
		b(wing,0,3.79,0,.61,.23,.54,"c87865")
	b(w.canopy[1],0,3.96,.52,9.66,.21,1.32,"546387")

func station(k,x,z,width,depth,approach):
	var n=node(loft,x,0,z)
	stations[k]=n
	h.items[k]=n
	goals[k]=Vector3(x,Y+.055,z+approach)
	if width>0:solids.append(Rect2(x-width*.5-.28,z-depth*.5-.28,width+.56,depth+.56))
	return n

func upstairs():
	loft=node(self,0,Y,0)
	for i in range(-24,16):h.finish_part(b(loft,6.,-.094,i*.4-3,48.,.18,.395,["e8ac80","f7c79a","f5bd8c"][i%3]),"Piso")
	for j in range(-1,3):
		var x=j*12.
		h.finish_part(b(loft,x,1.69,-12.81,12.,3.42,.18,["ffcfca","a9dbce"][int(j>0)]),"Pared")
		for i in 20:b(loft,x-5.7+i*.6,1.74,-12.7,.19,3.22,.04,"ffe3c2" if j<=0 else "bde9db")
		for y in [.14,3.3]:b(loft,x,y,-12.65,12.,.2,.21,"fff4dc")
		for i in 9:star(loft,Vector3(x+i-4,2.97-.22*cos(i),-12.58),.067)
		if j==0:b(loft,29.88,.36,-4.8,.15,.72,15.94,"fff2d3")
		e(loft,x,.024,0,7.1,.05,4.73,"fff4ce")
		e(loft,x,.045,0,6.79,.05,4.46,["ed88b4","69c0c4"][int(j>0)])
	# Divisiones livianas: se ve de un lado al otro y se pasa por el medio.
	for x in PASOS:partition(x)
	playroom()
	g.sala.build()
	gym()
	g.musica.build()
	g.terraza.build(g)
	var n
	n=station("Bajar",9.6,3.08,0.,0.,-.68)
	b(n,0,.06,0,1.18,.11,.52,"db8664")
	update_navigation()
	loft.hide()

const PASOS=[-18.,-1.,6.,18.]
func ambiente(x):
	var names=["Terraza","Playroom","Cine","Gimnasio","Estudio"]
	for i in PASOS.size():
		if x<PASOS[i]:return names[i]
	return names[-1]

func partition(x):
	for s in [-1,1]:
		var length=11.51 if s<0 else 1.91
		var z=s*2.24-(4.8 if s<0 else 0.)
		b(loft,x,.5,z,.18,1.,length,"ffd9e2")
		b(loft,x,1.03,z,.26,.09,length,"fff4db")
		b(loft,x,2.55,z,.2,.14,length,"fff4db")
		var posts=maxi(2,roundi(length/.72))
		for i in posts:b(loft,x,1.79,z-length*.5+.1+i*(length-.2)/(posts-1),.08,1.5,.08,["ffb9c8","9fd9cf","ffe1a0","c9b4f2"][i%4])
		solids.append(Rect2(x-.38,-13. if s<0 else 1.06,.76,11.94 if s<0 else 2.36))
	for s in [-1,1]:b(loft,x,1.3,s*1.2,.24,2.6,.2,"fff4db")
	b(loft,x,2.66,0,.24,.2,2.6,"ff9fb4")

func cabinet(k,x,z,c,art):
	# Maquinita: marquesina, pantalla, palanca y botones.
	var n=station(k,x,z,1.24,1.15,1.17)
	b(n,0,.45,0,1.2,.9,1.,c)
	b(n,0,1.55,-.2,1.2,1.3,.62,c)
	for s in [-1,1]:
		b(n,.6*s,1.15,-.05,.08,2.3,1.08,"fff0d6")
		b(n,.3*s,.42,.52,.36,.5,.03,"ffe08a")
	b(n,0,1.52,.13,1.02,.92,.05,"2a2350").rotation.x=-.12
	b(n,0,1.52,.165,.9,.8,.02,art[0]).rotation.x=-.12
	for i in 6:e(n,-.32+.13*i,1.32+.13*fmod(i*2.3,3.),.2,.13,.13,.03,art[1+i%2])
	b(n,0,.98,.44,1.12,.1,.46,"4a3f78").rotation.x=.18
	b(n,-.28,1.13,.44,.05,.24,.05,"e6ecf7")
	e(n,-.28,1.27,.44,.15,.15,.15,"ff5f6f")
	for i in 3:e(n,.06+i*.17,1.05,.45,.12,.08,.12,["ffd257","6fd6c0","8fb4ff"][i])
	b(n,0,2.26,.08,1.2,.32,.74,"ffd257")
	star(n,Vector3(0,2.26,.47),.13)
	return n

func table_legs(n,x,z,high,c):
	for s in [-1,1]:
		for t in [-1,1]:b(n,x*s,high*.5,z*t,.18,high,.18,c)

func playroom():
	# Tele grande al fondo, con luz ambiental.
	var n=station("Cine",-6.,-12.1,4.9,1.1,1.5)
	n.scale=Vector3.ONE*1.45
	b(n,0,.32,0,3.33,.5,.66,"ce8359")
	for i in 3:b(n,i-1,.33,.34,.91,.36,.04,accent[i])
	b(n,0,1.52,-.1,3.09,1.81,.15,"343052")
	screen=node(n,0,1.52,-.018)
	screen=b(screen,0,0,0,2.94,1.67,.024,"6e6099")
	screen.mesh=QuadMesh.new()
	n=station("Mandos",-2.5,-12.05,1.18,.9,1.08)
	b(n,0,.46,0,1.16,.88,.77,"82bebe")
	for s in [-1,1]:
		e(n,s*.23,1,0,.41,.22,.49,accent[int(s+1)])
		for a in [-1,1]:e(n,s*.23+a*.08,1.11,0,.082,.073,.077,"442750")
	n=station("Sillón",-6.,-8.3,4.4,1.25,-1.18)
	b(n,0,.12,0,4.2,.24,1.1,"8a4a6a")
	e(n,0,.42,0,4.4,.91,1.31,"af6482")
	for i in 3:
		e(n,(i-1)*1.36,.69,0,1.4,.32,1.33,"ffadbf")
		e(n,(i-1)*1.4,1.01,.47,1.5,1.14,.49,"ef879f")
	for s in [-1,1]:
		e(n,s*2.12,.72,0,.5,.8,1.3,"ef879f")
		e(n,s*1.5,1.09,.21,.54,.58,.26,"ffe188").rotation.z=.35*s
	cabinet("Estrellas",-16.6,-12.05,"5a4fb0",["2d2a66","ffd257","ffffff"])
	cabinet("Topos",-14.9,-12.05,"58b368",["8fd07a","c98f63","ffffff"])
	cabinet("Ladrillos",-13.2,-12.05,"ff8f7a",["3a2f70","ff8fb7","7fd6c0"])
	n=station("Pinball",-11.1,-11.6,1.1,1.95,1.5)
	table_legs(n,.42,.78,.8,"4a3f78")
	var bed=node(n,0,.92,0)
	bed.rotation.x=.12
	b(bed,0,0,0,1.02,.26,1.9,"ff6f91")
	b(bed,0,.14,0,.88,.03,1.74,"5a3f9e")
	for i in 5:e(bed,[-.2,.22,0,-.3,.3][i],.2,[-.45,-.5,-.12,.12,.16][i],.17,.13,.17,["ff8fb7","ffd257","7fd6c0","b39cf5","b39cf5"][i])
	for s in [-1,1]:b(bed,s*.17,.19,.62,.26,.05,.07,"ffd257").rotation.y=-s*.4
	b(n,0,1.6,-.86,1.06,.86,.2,"ff6f91")
	b(n,0,1.6,-.75,.9,.7,.03,"ffe9a8")
	star(n,Vector3(0,1.6,-.71),.2)
	n=station("Pool",-13.,-4.6,3.4,1.95,1.55)
	table_legs(n,1.4,.68,.7,"8a4f36")
	b(n,0,.78,0,3.3,.26,1.85,"a5633f")
	b(n,0,.9,0,2.94,.06,1.5,"38ad82")
	for s in [-1,1]:
		for i in 3:e(n,(i-1)*1.46,.935,.74*s,.2,.03,.2,"1f2a3a")
	for i in 7:
		var row=[0,1,1,2,2,2,5][i]
		var at=[0,-.5,.5,-1,0,1,0][i]
		e(n,.5+row*.13 if i<6 else -.8,1.,at*.15,.13,.13,.13,["ffd257","4f8fe8","f0604f","9a6be0","ff9a4d","49b87a","ffffff"][i])
	b(n,-1.1,1.02,.12,1.1,.035,.035,"e9b36f").rotation.y=.12
	n=station("Ping pong",-6.,-3.9,3.1,1.8,1.5)
	table_legs(n,1.25,.6,.74,"dfe6f2")
	b(n,0,.78,0,3.,.09,1.65,"3f7fd0")
	b(n,0,.83,0,3.,.012,.04,"ffffff")
	for s in [-1,1]:
		b(n,0,.83,s*.8,3.,.012,.04,"ffffff")
		b(n,s*1.48,.83,0,.04,.012,1.65,"ffffff")
		e(n,s*1.,.88,.3*s,.3,.05,.27,["ff6f91","ffb15e"][int(s>0)])
		b(n,s*1.17,.88,.3*s,.17,.045,.07,"c98354")
	b(n,0,.94,0,.03,.2,1.72,"fff6e2")
	e(n,.45,.9,-.2,.09,.09,.09,"fff6d8")
	n=station("Metegol",-12.6,.8,2.15,1.35,1.35)
	table_legs(n,.86,.5,.62,"8a4f36")
	b(n,0,.78,0,2.1,.4,1.2,"b9754b")
	b(n,0,.95,0,1.9,.08,1.,"58b368")
	for i in 6:
		var rod=node(n,-.82+i*.33,1.08,0)
		b(rod,0,0,0,.035,.035,1.5,"dfe6f2")
		e(rod,0,0,.8 if i%2 else -.8,.09,.09,.16,"4a2a5e")
		for j in [1,3,4,4,3,1][i]:b(rod,0,-.03,(j-([1,3,4,4,3,1][i]-1)*.5)*.24,.07,.22,.09,["ff6f91","4f8fe8"][i%2])
	n=station("Caballete",-9.65,-11.9,1.48,1.,1.21)
	for s in [-1,1]:b(n,s*.44,.96,0,.11,2.03,.12,"c37852").rotation.z=s*.2
	b(n,0,1.42,.1,1.6,1.15,.09,"fff4cf")
	g.studio.face(n,1.46,.93,Vector3(0,1.42,.158))
	n=station("Oso",-2.2,-7.4,1.1,1.,1.1)
	bear(n,Vector3.ZERO,1.47)

func gym():
	# Los aparatos miran a la sala, con el espejo detrás.
	var n=station("Pedales",8.7,-9.9,1.36,1.93,1.7)
	n.rotation.y=PI
	for s in [-1,1]:
		b(n,0,.12,s*.68,1.03,.18,.18,"464a73")
		b(n,0,.56,s*.64,.135,.94,.14,"f09276")
	b(n,0,.5,0,.19,.15,1.46,"69bdd1")
	e(n,0,.98,.52,.6,.19,.46,"504785")
	b(n,0,1.14,-.56,.9,.14,.16,"553d69")
	crank=node(n,0,.47,.07)
	hoop(crank,Vector3.ZERO,.315,.063,"ffe6c3").rotation.z=PI/2
	for s in [-1,1]:b(crank,s*.21,.26*s,0,.42,.071,.18,"58416e")
	n=station("Cinta",12.,-9.7,1.55,2.55,1.95)
	n.rotation.y=PI
	b(n,0,.16,0,1.55,.29,2.5,"3d4565")
	for i in 12:belt.append(b(n,0,.316,0,1.34,.035,.146,"7996aa"))
	for s in [-1,1]:b(n,s*.69,.83,-1.1,.11,1.36,.12,"e18b6b")
	b(n,0,1.42,-1.1,1.53,.14,.16,"354866")
	weights=station("Pesas",15.3,-10.2,.67,.45,1.1)
	b(weights,0,.24,0,.7,.47,.39,"638697")
	for i in 2:
		var hand=node(g.mora.limbs[i],0,-.43,0)
		for parent in [node(weights,0,.57,.19*i-.09),hand]:
			b(parent,0,0,0,.46,.055,.06,"b3c5ce")
			for side in [-1,1]:e(parent,side*.17,0,0,.11,.18,.18,"f38468")
		dumbbells.append(hand)
	n=station("Rebote",8.6,-4.2,1.22,1.2,1.2)
	ball=e(n,0,.62,0,1.26,1.26,1.26,"f29274")
	n=station("Bolsa",15.6,-4.6,1.1,1.,1.25)
	b(n,0,.08,-.62,1.2,.16,.5,"464a73")
	b(n,0,1.5,-.62,.14,3.,.14,"f09276")
	b(n,0,2.95,-.3,.14,.14,.8,"f09276")
	bag=node(n,0,2.9,0)
	b(bag,0,-.3,0,.05,.6,.05,"b3c5ce")
	e(bag,0,-1.2,0,.62,1.5,.62,"ff6f91")
	for y in [-.85,-1.5]:e(bag,0,y,0,.65,.12,.65,"fff0d6")
	star(bag,Vector3(0,-1.18,.33),.15)
	# Estudio de baile.
	n=station("Baile",22.,-5.6,0.,0.,0.)
	for i in 25:
		var tile=b(n,(i%5-2)*.72,.045,(floori(i/5.)-2)*.72,.69,.07,.69,accent[i%5])
		dance_floor.append(tile)
	n=station("Yoga",12.,-4.6,1.42,2.47,1.84)
	n.rotation.y=PI
	b(n,0,.074,0,1.57,.11,2.72,"aa80d5")
	for j in 7:b(n,0,.134,j*.33-1,1.48,.012,.027,"eedbff")

var bag
var dance_floor=[]
var dance_step=-1

func update_navigation():
	var obstacles=solids.duplicate()
	for d in g.furniture.data:
		if not d.get("upper",false) or int(d.k) in g.furniture.FLAT:continue
		var half=g.furniture.SIZES[int(d.k)]*.5+.26
		obstacles.append(Rect2(d.x-half,d.z-half,half*2,half*2))
	graph.region=Rect2i(-147,-62,295,77)
	graph.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	graph.update()
	graph.fill_solid_region(graph.region,false)
	for r in obstacles:
		var a=Vector2i(ceili(r.position.x*5.-.001),ceili(r.position.y*5.-.001))
		var cells=Rect2i(a,Vector2i(ceili(r.end.x*5.-.001),ceili(r.end.y*5.-.001))-a).intersection(graph.region)
		if cells.has_area():graph.fill_solid_region(cells,true)

func go_top(k,p):
	end_action()
	var m=g.mora
	var dest=goals.get(k,p)
	var start=Vector2i(roundi(m.position.x*5),roundi(m.position.z*5))
	var end=Vector2i(roundi(dest.x*5),roundi(dest.z*5))
	if not graph.is_in_boundsv(end) or graph.is_point_solid(end):return
	var ids=graph.get_id_path(start,end)
	if ids.is_empty():return
	m.pose("",0)
	m.velocity=Vector2.ZERO
	for id in ids:m.path.append(Vector3(id.x*.2,Y+.055,id.y*.2))
	m.speed=3.4
	g.busy=k
	g.follow=true
	g.free_cam=false

func travel(k=""):
	if climbing:return
	if upper:
		pending=k
		go_top("Bajar",goals.Bajar)
	else:
		g.wake()
		pending=k
		g.mora.go(FOOT,true)
		g.busy="Escalera"

func cross():
	var m=g.mora
	climbing=true
	m.velocity=Vector2.ZERO
	m.speed=2.89
	var path=PackedVector3Array([FOOT])
	for i in 18:path.append(Vector3(15.12-i*.287,Y*(i+1)/18.+.055,4.5))
	path.append(TOP)
	path.append(goals.Bajar)
	if upper:path.reverse()
	m.path=path
	g.busy="Llegada"
	g.autofocus()
	g.radius=13
	g.pitch=.43

func landing():
	climbing=false
	upper=not upper
	var k=pending
	pending=""
	g.autofocus()
	if upper:
		g.say("¡A jugar!")
		if k in goals:go_top("",goals[k])
	elif k in ["Dormir","Ropa","Luma","Manos","TV"]:g.act(k)
	elif k!="":g.vida.go(k)

func end_action():
	if activity=="Hamaca":swing.rotation.x=0
	if activity!="" and last_room is Vector3:g.mora.position=last_room
	if activity=="Rebote":
		ball.scale.y=1.26
		ball.position.y=.63
	activity=""
	g.sight.keep=null
	g.mora.pose("",0)

func use(k):
	if entrance.use(k):return true
	var m=g.mora
	if k=="Microondas":
		use_microwave()
		return true
	if k in doors:
		var frame=doors[k][0]
		frame.set_meta("manual",not frame.get_meta("manual"))
		g.sound.play("madera")
		return true
	if k=="Preparar pizza":
		if m.position.distance_to(g.city.sections[workstation()])>.6:g.say("Despejá el camino");return true
		m.rotation.y=PI+h.items[workstation()].rotation.y
		var chef=g.vida.afternoon
		if chef.d.recipe=="" or chef.d.wait>0:return true
		g.chef.open_step(chef.RECIPES[chef.d.recipe][1][chef.d.stage],func():practice=1.2)
		g.sound.play("madera")
		return true
	if k in ["Hamaca","Tobogán"]:
		if m.position.distance_to(g.city.sections[k])>.38:return true
		activity=k
		clock=0.
		next_key=1.
		last_room=m.position
		m.pose("",0)
		m.velocity=Vector2.ZERO
		g.sound.play("madera")
		return true
	if g.sala.use(k) or g.musica.use(k) or g.huerta.use(k) or g.terraza.use(k) or g.obras.use(k) or g.pasarela.use(k) or g.cuentos.use(k) or g.cielo.use(k) or g.plaza.use(k) or g.casas.use(k) or g.vete.use(k):return true
	if k in g.salon.JUEGOS and k in stations:
		last_room=m.position
		activity="Salón"
		m.rotation.y=PI
		m.pose("",0)
		g.salon.open(k)
		return true
	if k in ["Escalera","Bajar"]:cross();return true
	if k=="Llegada":landing();return true
	if k=="Compu" and activity=="Compu":g.vida.games.desktop();return true
	if k not in stations and k not in ["Compu","Reposera","Flotador","Escalerilla"]:return false
	if k=="Mandos":g.vida.games.console();return true
	if k=="Caballete":g.draw_panel();return true
	if k=="Cine":
		m.rotation.y=PI
		g.set_program(0 if g.cinema.channel==6 else maxi(2,g.cinema.channel+1),true)
		return true
	if k=="Oso":
		var toy=stations[k]
		g.create_tween().tween_property(toy,"rotation:y",toy.rotation.y+TAU,.84).set_trans(Tween.TRANS_SINE)
		g.sound.play("gato")
		m.pose("Saltar",.64)
		return true
	if k=="Flotador":ride=not ride;return true
	if k=="Escalerilla":
		m.go(Vector3(3,.055,4.79) if w.swimming else Vector3(3,.055,6.62))
		return true
	last_room=m.position
	activity=k
	clock=0.
	next_key=0.
	m.pose("Sentarse",99.)
	m.rotation.y=PI
	match k:
		"Compu":m.position=chair.global_position+Vector3.UP*.54
		"Reposera":m.position=Vector3(-4.14,.44,8.)
		"Sillón":
			m.position=stations[k].to_global(Vector3(0,.78,-.06))
			if g.cinema.channel==0:g.cinema.channel=2
		"Pesas","Bolsa":m.position=goals[k];m.pose("",99.)
		"Pedales":m.position=stations[k].to_global(Vector3(0,.95,.43))
		"Rebote":m.position=stations[k].global_position+Vector3.UP*1.18
		_:
			m.pose("Bailar" if k=="Baile" else "",99.)
			m.position=stations[k].global_position+Vector3.UP*(.32 if k=="Cinta" else .14)
	if g.chef.tareas.TAREAS.has(k):
		# De frente a la cámara, y con el espejo detrás.
		m.rotation.y=PI if k=="Bolsa" else 0.
		g.look_at_mora(7.4)
		if k=="Bolsa":g.yaw=.9;g.pitch=.36
		g.sight.keep=stations[k]
		g.chef.play(k,func():end_action();g.world.energy=minf(1.,g.world.energy+.1);g.world.fun=1.;g.autofocus(),Callable(),func():end_action();g.autofocus())
	g.world.fun=1.
	return true

func training():return g.chef.active() and g.chef.task!=null and g.chef.task.name==activity

func exercise():
	var m=g.mora
	var a=clock*5.
	for i in 2:
		dumbbells[i].visible=activity=="Pesas"
		weights.get_child(i+1).visible=activity!="Pesas"
	var play=training()
	lift=move_toward(lift,1. if g.chef.tareas.up else 0.,g.get_process_delta_time()*5.)
	bag.rotation.x=.5*sin(g.time*7.)*g.chef.squash if activity=="Bolsa" else move_toward(bag.rotation.x,0.,.02)
	if activity=="Baile" and int(clock*3.)!=dance_step:
		dance_step=int(clock*3.)
		for i in dance_floor.size():dance_floor[i].material_override=h.paint(accent[(i*3+dance_step*2)%5])
	match activity:
		"Pesas":
			for i in 2:
				m.limbs[i].rotation.x=lerpf(-.5,-2.9,smoothstep(0.,1.,lift)) if play else -1.28+.97*cos(clock*3.4+i*PI)
				m.limbs[i].rotation.z=.17 if i else -.17
			if play:m.body.position.y-=.05*sin(PI*lift)
		"Bolsa":
			for i in 2:m.limbs[i].rotation.x=-1.1-(.75*g.chef.squash if i==int(g.chef.progress*9.)%2 else 0.)
			m.body.rotation.y=.35*g.chef.squash*(1 if int(g.chef.progress*9.)%2 else -1)
		"Pedales":
			crank.rotation.x=-a
			for i in 2:
				m.limbs[i].rotation.x=-1.26
				m.limbs[i+2].rotation.x=-.82+.58*sin(a+i*PI)
		"Cinta":
			for i in belt.size():belt[i].position.z=fposmod(.7*clock+i*.2,2.4)-1.2
			for i in 4:m.limbs[i].rotation.x=.65*sin(a)*(1 if i in [0,3] else -1)
			m.body.position.y+=.067*abs(sin(a))
		"Yoga":
			var aim=g.chef.tareas.target() if play else Vector2(46.*sin(clock*1.7),0)
			m.body.rotation.z=-.0078*aim.x
			for i in 2:m.limbs[i].rotation.z=(1 if i else -1)*(2.53-.012*aim.y)
			if play:m.limbs[3].rotation.x=-.9*smoothstep(.2,.5,g.chef.progress)
		"Rebote":
			var squash=.3*g.chef.squash if play else .25*abs(sin(a))
			ball.scale.y=1.26-squash
			ball.position.y=ball.scale.y*.5
			m.position.y=Y+1.19-squash+(.85*sin(PI*g.chef.squash) if play else 0.)
		"Reposera":m.body.rotation.x=-.48
	if activity in ["Pedales","Rebote","Cinta"] and clock>=next_key:
		next_key=clock+.61
		g.sound.play("pasto")
	if clock>8 and not play and activity in ["Pesas","Pedales","Cinta","Yoga","Rebote","Baile"]:
		end_action()
		ball.scale.y=1.26
		ball.position.y=.63

func yard():
	g.huerta.setup(g)
	g.obras.setup(g)
	g.pasarela.build()
	var basin=node(self,1,0,8)
	b(basin,0,-1.12,0,7.3,.16,5.35,"368fbd")
	for i in 18:
		for j in 13:
			b(basin,i*.4-3.4,-1.038,j*.4-2.4,.38,.022,.38,["68d1de","6bc4e1","91e2ef"][(i+j*7)%3])
	for s in [-1,1]:
		b(basin,3.6*s,-.53,0,.16,1.19,5.38,"5eb2cd")
		b(basin,0,-.53,2.63*s,7.3,1.19,.16,"409bbb")
		for i in 15:b(basin,i*.5-3.5,.047,s*2.72,.492,.135,.39,"fff2ca")
		for i in 10:b(basin,s*3.56,.047,i*.5-2.25,.39,.135,.49,"f4d09e")
	var ladder=h.group("Escalerilla",Vector3(3,0,5.3))
	g.city.sections.Escalerilla=Vector3(3,0,5.1)
	for s in [-1,1]:
		var rail=hoop(ladder,Vector3(.43*s,.26,.06),.395,.054,"c2dfea")
		rail.rotation.z=PI/2
		b(ladder,.43*s,-.34,.45,.09,1.29,.09,"b6d7e5")
	for i in 4:b(ladder,0,-.2*i,.44,.91,.09,.21,"bedbe9")
	floatie=h.group("Flotador",Vector3(-.87,.18,8.68))
	hoop(floatie,Vector3.ZERO,.63,.159,"ff7594")
	for i in 8:e(floatie,.63*cos(i*PI/4),.113,.63*sin(i*PI/4),.22,.11,.22,"fff4dd")
	for i in 3:waves.append(hoop(basin,Vector3.ZERO,.47,.014,"c0faff"))
	var seat=h.group("Reposera",Vector3(-4.14,0,8),1.31,2.5)
	g.city.sections.Reposera=Vector3(-5.1,0,8)
	for i in 9:
		var plank=b(seat,0,.43+maxi(i-5,0)*.16,i*.27-1.08,1.24,.13,.27,["ff8a81","fff1d8"][i%2])
		if i>=5:plank.rotation.x=-.55
	for s in [-1,1]:
		for t in [-1,1]:b(seat,s*.49,.2,t*.61,.12,.46,.13,"916045")
	var parasol=node(self,-5.93,0,9.31)
	w.solid(-5.93,9.31,.18,.18)
	b(parasol,0,1.45,0,.13,2.9,.13,"aa694d")
	for i in 12:
		var a=i*TAU/12
		var blade=node(parasol,0,2.86,0)
		blade.rotation.y=a
		e(blade,0,0,.8,.92,.31,2.1,["ffb15c","fff4cc"][i%2]).rotation.x=.26
	for tree in w.close_trees:
		for s in [-1,1]:
			var limb=node(tree,0,1.24,0)
			b(limb,s*.46,.64,0,.21,1.61,.23,"945b4a").rotation.z=-s*.69
			sway.append(limb)
			for i in 4:e(limb,s*(1.05+.21*i),1.24+.4*sin(i*2),.8*cos(i),1.34,1.35,1.37,["93c959","5caa79","a9d373","ed9998"][i])

func pool_tick(dt):
	var m=g.mora
	var p=m.position
	var edge=minf(3.52-abs(p.x-1),2.53-abs(p.z-8))
	var inside=edge>0 and not upper and not climbing
	if inside!=w.swimming:g.sound.play("agua")
	w.swimming=inside
	wet=move_toward(wet,smoothstep(-.13,.69,edge) if inside else 0.,dt*3.8)
	if not inside:ride=false
	var t=g.time
	w.water.material_override.set_shader_parameter("centro",Vector2(p.x,p.z))
	w.water.material_override.set_shader_parameter("fuerza",wet*(.32+.68*m.gait))
	# Leave the ring floating when the swimmer reaches the coping.
	if ride and (absf(p.x-1.)>2.54 or absf(p.z-8.)>1.71):ride=false
	if ride:floatie.position=p+Vector3.UP*.185
	else:floatie.position.y=.166+.047*sin(t*2)
	floatie.position.x=clampf(floatie.position.x,-1.54,3.54)
	floatie.position.z=clampf(floatie.position.z,6.29,9.71)
	if wet>0:
		m.body.position.y=lerpf(m.body.position.y,.24 if ride else -.041,wet)+.045*sin(t*3)
		m.body.rotation.x=wet*(.12 if ride else .79+.31*m.gait)
		for i in 2:
			m.limbs[i].rotation.z=(1.16+.65*sin(t*5))*wet*(1 if i else -1)
			m.limbs[i+2].rotation.x=wet*(-1.27 if ride else .59*sin(t*6+i*PI))
		w.fun=1.
	for i in 3:
		var u=fmod(t*.77+i/3.,1.)
		waves[i].visible=inside and edge>.45+u
		if waves[i].visible:
			waves[i].position=Vector3(p.x-1,.102,p.z-8)
			waves[i].scale=Vector3(1+u*2,.29,1+u*2)

func tick(dt):
	entrance.tick(dt)
	g.sala.tick(dt)
	g.musica.tick(dt)
	g.huerta.tick(dt)
	g.terraza.tick(dt)
	g.plaza.tick(dt)
	g.calles.tick(dt)
	g.obras.tick(dt)
	detail_tick(dt)
	bed_tick(dt)
	work(dt)
	exercise()
	play_tick()
	pool_tick(dt)
	for i in sway.size():sway[i].rotation.z=.048*sin(g.time*1.48+i)
	if upper:
		g.next_cat=g.time+2.
		if not climbing and activity=="" and g.busy=="" and g.mora.stick.length()>.1 and g.mora.position.distance_to(goals.Pesas)<.27:
			g.mora.velocity=Vector2.ZERO
			g.pad.value=Vector2.ZERO
			use("Pesas")
	for light in patio_lights:light.light_energy=.86 if g.lamp or g.hour<7 or g.hour>18 else 0.

func cut():
	var p=g.mora.position
	var external=w.outside_house()
	loft.visible=upper or ((climbing or on_steps) and p.y>1.84)
	g.sight.dismiss(shell,not external or climbing or on_steps)
	stairs.visible=upper or climbing or p.z>3.1 or g.free_cam
	if upper or climbing or on_steps:
		for n in w.canopy:n.hide()
		for n in w.walls:n.hide()
		h.wall.hide()
	if upper:
		for n in w.rear:n.hide()

func locked():
	return climbing or (rest_mix>0 and not g.rest)

func cancel():
	practice=0.
	if activity!="":end_action()
	if rest_mix>0:g.rest=false

# Módulos que guardan lo suyo. Sumar uno es sumar su nombre.
const GUARDA=["sala","musica","huerta","obras","gente","vete","plaza","cuentos","cielo","compu"]
func save_into(data):
	entrance.save_into(data)
	data["salon"]=g.salon.records
	for k in GUARDA:data[k]=g.get(k).save()
	data["micro17"]=[microwave,remaining,warm,turntable.rotation.y]
	data["piso"]=upper
	data["cine"]=g.cinema.channel
	data["cine_luz"]=g.cinema.leds
	data["cine_volumen"]=g.cinema.volume
	data["manta"]=bed_color
	if on_steps:data["escalon"]=true
	elif climbing:data.mora=g.vec(goals.Bajar if upper else FOOT)
	elif activity!="" and last_room is Vector3:data.mora=g.vec(last_room)

func restore(data):
	entrance.restore(data)
	g.salon.records.clear()
	for k in GUARDA:g.get(k).restore(data.get(k))
	if data.get("salon") is Dictionary:
		for k in data.salon:
			if k in g.salon.JUEGOS and (data.salon[k] is float or data.salon[k] is int):g.salon.records[k]=maxi(0,int(data.salon[k]))
	var oven=data.get("micro17")
	if oven is Array and oven.size()==4 and oven.all(func(x):return (x is int or x is float) and is_finite(x)):
		microwave=clampi(int(oven[0]),0,4)
		remaining=clampf(oven[1],0.,20.)
		warm=clampf(oven[2],0.,9.)
		turntable.rotation.y=oven[3]
		if microwave>=2:
			if g.vida.state.plate=="servido":load_plate()
			else:
				microwave=0
				remaining=0.
	g.cinema.channel=clampi(int(data.get("cine",0)),0,6)
	g.cinema.leds=data.get("cine_luz",true)==true
	var volume=data.get("cine_volumen",.5)
	g.cinema.volume=clampf(volume,0.,1.) if volume is float or volume is int else .5
	upper=data.get("piso",false)==true
	on_steps=data.get("escalon",false)==true
	if on_steps:g.mora.position.y=.055+Y*clampf((15.41-g.mora.position.x)/5.16,0.,1.)
	elif upper:g.mora.position.y=Y+.055
	bed_color=clampi(int(data.get("manta",0)),0,4)
	g.decor.blankets.material_override=h.paint(accent[bed_color])

var prep
var dough
var sauce
var cheese
var blender_top
var smoothie
var pieces
var turntable
var hum
var microwave_door
var display
var light_panel
var warm=0.
var microwave=0
var remaining=0.
var crust
var steam=[]
var sandwich=[]
var stove=preload("res://hornallas.gd").new()
var pot
var bowl
var batter
var cake
var noodles
var broth
var pasta_sauce
var ingredients=[]
var oven_pie
var utensil


var toys=[]
var doors={}

var swing
var practice=0.

var note=0.

func details():
	# Sunburst rug, welcome lights, embroidery and mouldings.
	for s in [-1,1]:
		var lamp=node(h.wall,s*1.91,2.59,-2.76)
		b(lamp,0,.44,0,.031,.89,.03,"744057")
		e(lamp,0,0,0,.39,.45,.39,"ffbc6c")
		hoop(lamp,Vector3(0,-.14,0),.17,.034,"ffd585")
		for i in 3:
			b(w.canopy[1],s*(1.61+i*.33),1.46,.37,.064,.4,.07,"588a4c")
			e(w.canopy[1],s*(1.61+i*.33),1.69,.37,.22,.19,.18,"ff9a77")
	for i in 5:
		var chain=node(loft,-3.3,2.35,-12.38)
		b(chain,0,.4,0,.037,.92,.03,"91556c")
		e(chain,0,0,0,.28,.39,.28,accent[i])
		chain.position.x+=.29*i
		chain.position.y+=.15*cos(i*2.)
	shelf(loft,-9.65,2.42,-12.45)
	for i in 8:
		var a=i*TAU/8.
		e(loft,cos(a)*2.26,.075,sin(a)*1.55,.23,.029,.23,"ffe9c7")
	mirrors.install(g)
	# Un espejo corrido en el gimnasio y otro en el estudio de baile.
	for spot in [[12.,10.6,["Pedales","Cinta","Pesas","Rebote","Bolsa","Yoga"]],[24.,9.,["Baile","Guitarra","Batería"]]]:
		var wide=spot[1]
		mirrors.add(loft,Vector3(spot[0],1.72,-12.5),Vector2(wide,2.6),spot[2].map(func(k):return stations[k]))
		for i in 4 if wide>10 else 2:
			b(loft,spot[0]+wide*(float(i)/(3 if wide>10 else 1)-.5),1.72,-12.48,.1,2.8,.1,"ff9fb4")
		for s in [-1,1]:b(loft,spot[0],1.72+s*1.35,-12.48,wide+.2,.1,.1,"ff9fb4")
	# Barra de baile, parlantes y banco del gimnasio.
	b(loft,24.,1.02,-12.1,8.4,.08,.08,"c98354")
	for x in [20.2,24.,27.8]:b(loft,x,.5,-12.2,.08,1.,.08,"c98354")
	for x in [19.05,28.95]:
		b(loft,x,.75,-11.9,.8,1.5,.7,"4a3f78")
		for y in [.42,1.02]:
			e(loft,x,y,-11.53,.52,.52,.1,"ffd257")
			e(loft,x,y,-11.48,.26,.26,.1,"5a3168")
		solids.append(Rect2(x-.65,-12.5,1.3,1.2))
	mirrors.add(h.items.Tocador,Vector3(0,2.14,-.34),Vector2(1.14,1.29))
	for j in 3:
		var cube=node(loft,-3.2+.42*j,.225,1.52+.35*sin(j*3))
		b(cube,0,0,0,.39,.42,.41,accent[j])
		star(cube,Vector3(0,0,.215),.069)
		cube.rotation.y=j*.26
	for s in [-1,1]:
		var c=node(loft,16.3+s*.22,.19,-10.)
		b(c,0,0,0,.065,.09,.57,"e6739b")
		for t in [-1,1]:e(c,0,0,.23*t,.19,.22,.21,"8461ab")
	blade=node(h.items.Tabla,0,1.4,0)
	b(blade,0,0,0,.043,.17,.52,"c1dfe8")
	b(blade,0,.04,.34,.078,.11,.24,"f48572")
	var blender=h.items.Batidora
	blender_top=node(blender,-.26,2.03,0)
	e(blender_top,.26,0,0,.61,.135,.51,"ec738e")
	e(blender_top,.26,.09,0,.21,.13,.21,"ffd881")
	smoothie=e(blender,0,1.62,0,.45,.41,.41,"fff1ae")
	pieces=node(blender,0,1.61,0)
	for i in 6:e(pieces,.12*sin(i*2),i*.046-.11,.12*cos(i*2),.14,.105,.13,"ffcc4a")
	var micro=h.group("Microondas",Vector3(20.35,0,-11.98),1.34,1.)
	g.city.sections.Microondas=micro.to_global(Vector3(0,0,1.05))
	b(micro,0,1.46,-.39,1.31,.93,.16,"36576a")
	for s in [-1,1]:
		b(micro,.59*s,1.46,0,.13,.92,.94,"f2d5ab")
		b(micro,0,1.46+.4*s,0,1.31,.13,.94,"fff4db")
	light_panel=b(micro,0,1.46,-.29,1.05,.69,.04,"ffd26e")
	microwave_door=node(micro,-.59,1.46,.51)
	var window=b(microwave_door,.59,0,0,1.18,.72,.07,"9fddff")
	window.material_override=h.paint("9fddff52",.16)
	window.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	b(microwave_door,1.06,0,.08,.08,.51,.11,"627693")
	turntable=node(micro,0,1.15,.063)
	e(turntable,0,0,0,.78,.037,.72,"b6d8df")
	hoop(turntable,Vector3.ZERO,.32,.02,"fff3c9")
	hum=AudioStreamPlayer3D.new()
	micro.add_child(hum)
	hum.stream=g.sound.bank.microondas
	hum.max_distance=6.
	b(micro,0,.86,.5,1.16,.3,.062,"355066")
	for side in [-1,1]:
		e(micro,side*.43,.87,.549,.15,.15,.07,"fb9a82" if side<0 else "92efad")
	for y in [-.32,.32]:b(microwave_door,.59,y,.048,1.2,.07,.03,"fff3c1")
	display=Label3D.new()
	micro.add_child(display)
	display.position=Vector3(0,.85,.55)
	display.pixel_size=.0038
	display.font_size=48
	var board=h.items.Tabla
	for child in board.get_children():
		if child is MeshInstance3D and is_equal_approx(child.position.y,1.24):child.hide()
	prep=node(board,0,1.22,0)
	dough=e(prep,0,0,0,.83,.34,.72,"ffdb94")
	sauce=e(prep,0,.061,0,.87,.046,.79,"d9493d")
	cheese=node(prep,0,.088,0)
	for i in 12:
		var r=.14 if i<4 else .31
		e(cheese,r*sin(i*2.4),0,r*cos(i*2.4),.145,.055,.13,"ffec94" if i%3 else "b73536")
	utensil=node(prep,0,.23,0)
	b(utensil,0,.13,0,.086,.49,.079,"995b43")
	e(utensil,0,-.16,0,.19,.27,.1,"ffc794")
	oven_pie=node(h.items.Horno,0,.49,.11)
	b(oven_pie,0,-.095,0,1.07,.045,.81,"a8b4c1")
	crust=e(oven_pie,0,0,0,1.,.19,.78,"ffab35")
	for i in 5:e(oven_pie,(i-2)*.17,.081,.12*cos(i*3),.123,.063,.14,"f95a35")
	for i in 6:steam.append(e(h.items.Horno,0,0,0,.084,.13,.078,"fff1dd"))
	for i in 8:
		var n=node(board,-.76+.215*i,1.1,-.45)
		g.city.fruit(n,g.vida.afternoon.RECIPES["Pizza de Mora"][0][i],0,0,0,.56)
		ingredients.append(n)
	for i in 5:
		var layer=e(board,0,1.21+i*.084,0,.68,.13,.61,["eba054","944730","ffce50","e3463e","f8b361"][i])
		sandwich.append(layer)
	bowl=node(board,0,1.2,0)
	e(bowl,0,.12,0,.76,.3,.76,"9fd8f2")
	hoop(bowl,Vector3(0,.2,0),.36,.03,"e4f7ff")
	batter=e(bowl,0,.21,0,.62,.1,.6,"ffe2ac")
	cake=node(board,0,1.21,0)
	for part in [["f0bd72",.0,.17,.4],["fff4e6",.15,.07,.42]]:
		var layer=MeshInstance3D.new()
		layer.mesh=CylinderMesh.new()
		layer.mesh.top_radius=part[3]
		layer.mesh.bottom_radius=part[3]
		layer.mesh.height=part[2]
		layer.mesh.radial_segments=24
		layer.position.y=part[1]+part[2]*.5
		layer.material_override=h.paint(part[0])
		cake.add_child(layer)
	var berries=node(cake,0,.24,0)
	for i in 6:e(berries,.27*cos(i*TAU/6.),.02,.27*sin(i*TAU/6.),.14,.15,.14,"ef385a")
	pot=node(board,0,1.18,0)
	var stockpot=MeshInstance3D.new()
	stockpot.mesh=CylinderMesh.new()
	stockpot.mesh.radial_segments=24
	stockpot.mesh.height=.23
	stockpot.mesh.top_radius=.39
	stockpot.mesh.bottom_radius=.35
	stockpot.position.y=.11
	stockpot.material_override=h.paint("6888a1",.3)
	pot.add_child(stockpot)
	hoop(pot,Vector3(0,.23,0),.389,.022,"dbf7f5")
	for s in [-1,1]:b(pot,s*.49,.17,0,.24,.07,.11,"41405e")
	broth=e(pot,0,.22,0,.76,.065,.72,"8cd4eb")
	noodles=node(pot,0,.26,0)
	for i in 8:hoop(noodles,Vector3(.17*cos(i),.015*i,.14*sin(i)),.155,.023,"ffe28b")
	pasta_sauce=e(pot,0,.41,0,.45,.068,.43,"e65337")
	for i in 4:
		var ring=hoop(h.items.Horno,Vector3(.31*(1 if i%2 else -1),1.32,.24*(1 if i>1 else -1)),.16,.03,"212139")
		ring.material_override=h.paint("35425c",.22)
	stove.setup(g)
	for i in w.doors.size():
		var pair=w.doors[i]
		var k="Puerta "+str(i+1)
		doors[k]=pair
		h.items[k]=pair[0]
		pair[0].set_meta("manual",false)
	playground()

func playground():
	var n=h.group("Hamaca",Vector3(16.4,0,9.6),2.9,3.65)
	g.city.sections.Hamaca=Vector3(16.4,.055,11.86)
	for s in [-1,1]:
		for d in [-1,1]:
			b(n,s*1.25,1.58,d*.57,.17,3.38,.18,"ce8757").rotation.x=-d*.35
			e(n,s*1.25,.11,d*1.14,.38,.24,.45,"65b8b5")
		b(n,s*1.25,1.33,0,.12,.16,1.43,"ffd468")
		e(n,s*1.25,3.16,0,.36,.34,.35,"ffb650")
	b(n,0,3.16,0,2.84,.18,.2,"b16b49")
	swing=node(n,0,3.08,0)
	for s in [-1,1]:
		hoop(swing,Vector3(s*.44,0,0),.125,.032,"638899")
		b(swing,s*.44,-1.29,0,.047,2.49,.047,"f7cf87")
		for j in 3:e(swing,s*.44,-2.36+j*.14,0,.113,.125,.113,accent[j])
	b(swing,0,-2.56,0,1.06,.13,.52,"f48698")
	for s in [-1,1]:b(swing,0,-2.54,s*.22,1.09,.12,.07,"ffcf79")
	n=h.group("Tobogán",Vector3(20.37,0,9.4),1.68,4.6)
	g.city.sections["Tobogán"]=Vector3(20.37,.055,6.6)
	for s in [-1,1]:
		b(n,s*.58,1.22,-1.73,.13,2.61,.13,"559aa9").rotation.x=.29
		b(n,s*.58,1.25,-.89,.14,2.48,.14,"559aa9")
		b(n,s*.58,2.45,-1.13,.14,.14,.69,"68cdbc")
		e(n,s*.58,2.52,-.89,.23,.23,.23,"ffc854")
	for j in 7:b(n,0,.25+j*.25,-2.03+j*.083,1.13,.11,.22,"ffb357")
	b(n,0,1.77,-1.16,1.22,.15,.76,"54c2bb")
	for j in 24:
		var a=slide_point(j/24.)
		var along=slide_point((j+1)/24.)-a
		var mid=a+along*.5
		var piece=node(n,0,mid.y-.06,mid.z)
		piece.rotation.x=atan2(-along.y,along.z)
		b(piece,0,0,0,1.04,.12,along.length()+.027,"69d6d3")
		for s in [-1,1]:
			b(piece,s*.55,.095,0,.13,.3,along.length()+.035,"ff8573")
			e(piece,s*.55,.23,0,.145,.105,along.length()+.06,"ffac77")

func slide_point(u):
	return Vector3(0,lerpf(1.84,.19,smoothstep(0.,1.,u)),-.8+3.*u)

func playing():
	return activity in ["Hamaca","Tobogán"]

func play_tick():
	if not playing():return
	var m=g.mora
	var t=clock
	var origin=h.items[activity].position
	var stop=0.
	var sit=0.
	if activity=="Hamaca":
		var u=clampf((t-1.1)/7.,0.,1.)
		var angle=.77*sin(u*TAU*3)*sin(PI*u)
		swing.rotation.x=angle
		var seat=swing.to_global(Vector3(0,-2.46,0))
		var approach=smoothstep(0.,1.1,t)-smoothstep(8.1,9.2,t)
		m.position=last_room.lerp(seat,approach)
		m.rotation.y=PI*(1.-smoothstep(.48,1.1,t))
		sit=approach
		m.body.rotation.x=-angle*.55
		for i in 2:
			m.limbs[i].rotation.x=(-3.03-angle)*approach
			m.limbs[i].rotation.z=(1 if i else -1)*.56*approach
			m.limbs[i+2].rotation.x=(-1.09+angle*.61)*approach
		stop=9.2
	else:
		m.rotation.y=0
		if t<3.5:
			var step=clampf((t-.45)/.42,0.,7.)
			var rise=floor(step)+smoothstep(.1,.9,fmod(step,1.))
			var foot=origin+Vector3(0,.055+.25*rise,-2.25+.084*rise)
			m.position=last_room.lerp(foot,smoothstep(0.,.45,t))
			for i in 2:
				var wave=sin(step*PI+i*PI)
				m.limbs[i].rotation.x=-2.23+.64*wave
				m.limbs[i+2].rotation.x=-.55-.53*wave
			if step>=next_key:
				next_key+=1.
				g.sound.play("madera")
		elif t<4.45:
			var u=smoothstep(3.5,4.45,t)
			m.position=origin+Vector3(0,1.805,-1.662).lerp(slide_point(0.),u)
			sit=u
		else:
			var u=clampf((t-4.45)/1.55,0.,1.)
			var exit=smoothstep(6.,6.87,t)
			m.position=origin+slide_point(u*u*(2.-u)).lerp(Vector3(0,.055,2.86),exit)
			sit=1.-exit
			m.body.rotation.x=-.28*sin(PI*u)
		if t>=3.5:
			for i in 2:
				m.limbs[i].rotation.z=(1 if i else -1)*2.38*sit
				m.limbs[i+2].rotation.x=-1.36*sit
		stop=6.87
	m.body.position.y=m.base.y-.36*sit
	if t>=stop:
		activity=""
		m.body.rotation.x=0.
		m.pose("",0)
		g.world.fun=1.
		g.sound.play("timbre")

func microwave_menu():
	var v=g.vida
	v.panel("¿Cuánto tiempo?")
	var row=v.row(1)
	for seconds in [3,6,12,20]:
		v.btn(row,str(seconds)+" s",heat_for.bind(seconds),"ffe394")
	v.btn(v.row(2),"Retirar",remove_plate,"ffbfad")
	v.btn(v.row(3),"Volver",v.close)

func heat_for(seconds):
	if microwave!=2 or not seconds in [3,6,12,20]:return
	g.close_panel()
	remaining=float(seconds)
	microwave=3
	g.sound.play("clic")
	g.save()

func load_plate():
	var tray=g.vida.tray
	if tray.get_parent()!=turntable:tray.reparent(turntable,false)
	tray.scale=Vector3.ONE*.7
	tray.rotation=Vector3.ZERO
	tray.position=Vector3(0,.045,0)

func remove_plate():
	if microwave not in [2,4]:return
	if g.sheet:g.close_panel()
	warm=9. if microwave==4 else 0.
	microwave=0
	remaining=0.
	g.vida.refresh()
	g.sound.play("madera")
	g.say("¡A la mesa!")
	g.save()

func use_microwave():
	var v=g.vida
	match microwave:
		0:
			microwave=1
			g.sound.play("madera")
			g.say("Tocá para poner el plato" if v.state.plate=="servido" else "¡Prepará un plato y traelo!")
		1:
			if v.state.plate!="servido" or v.eating>0:
				microwave=0
				g.sound.play("madera")
				return
			load_plate()
			microwave=2
			g.say("Elegí el tiempo")
			microwave_menu()
		2:microwave_menu()
		3:
			g.vida.panel("Faltan "+str(ceili(remaining))+" segundos")
			g.sheet.set_meta("micro",true)
			g.vida.btn(g.vida.row(1),"Detener",stop_heating,"ffbdaf")
			g.vida.btn(g.vida.row(2),"Seguir",g.vida.close)
		4:remove_plate()

func stop_heating():
	if microwave!=3:return
	g.close_panel()
	remaining=0.
	microwave=2
	hum.stop()
	g.save()

func tick_microwave(dt):
	var open=microwave in [1,2,4]
	microwave_door.rotation.y=move_toward(microwave_door.rotation.y,-1.57 if open else 0.,dt*4.)
	var heating=microwave==3 and is_zero_approx(microwave_door.rotation.y)
	light_panel.visible=heating
	if heating:
		if not hum.playing:hum.play()
		hum.volume_db=linear_to_db(maxf(.00001,g.fx*.35))
		turntable.rotate_y(dt*1.5)
		remaining=maxf(0.,remaining-dt)
		if remaining<=0:
			microwave=4
			hum.stop()
			if g.sheet and g.sheet.has_meta("micro"):g.close_panel()
			g.sound.play("timbre")
			g.say("¡Listo! Tocá el microondas")
			g.save()
	elif hum.playing:hum.stop()
	var digits="0:%02d"%ceili(remaining)
	if display.text!=digits:display.text=digits
	warm=maxf(0.,warm-dt)

var fruit_batch
var blade
var last_blend=[]
func blend_tick(a,dt):
	var blending=a.recipe=="Licuado"
	var stage=a.stage if blending else -1
	var running=stage==8 and a.wait>0
	var washing=a.dirty_jar and g.vida.state.sink>0
	h.items.Batidora.get_node("Jarra").visible=not washing
	blender_top.visible=not washing
	blender_top.rotation.z=move_toward(blender_top.rotation.z,1.68 if stage in [4,5,6] else 0.,dt*4.)
	g.sound.motor("licuadora",running,g.mora.position.distance_to(pieces.global_position))
	if blending and last_blend!=a.blend:
		last_blend=a.blend.duplicate()
		if is_instance_valid(fruit_batch):fruit_batch.free()
		fruit_batch=node(h.items.Bacha,0,1.17,0)
		var count=a.blend.size()-1
		for i in count:g.city.fruit(fruit_batch,a.blend[i],(i-(count-1)*.5)*.21,0,0,.78)
		var tint=Color(g.city.color(a.blend[0]))
		for i in pieces.get_child_count():
			var color=g.city.color(a.blend[i%count])
			pieces.get_child(i).material_override=h.paint(color)
			tint=tint.lerp(Color(color),.3)
		smoothie.material_override=h.paint(tint.lerp(Color.WHITE,.44 if a.blend[-1]=="Leche" else .13).to_html(false))
	if is_instance_valid(fruit_batch):
		fruit_batch.visible=stage in [1,2]
		if fruit_batch.visible:
			var target=h.items.Bacha if stage==1 else h.items.Tabla
			var carrying=practice<=0
			if carrying:target=g.mora
			if fruit_batch.get_parent()!=target:fruit_batch.reparent(target)
			var destination=Vector3(0,.52,.42) if carrying else Vector3(0,1.17+.045*sin(g.time*10),0)
			fruit_batch.position=fruit_batch.position.lerp(destination,1.-exp(-dt*13.))
			if carrying:
				for arm in g.mora.limbs.slice(0,2):arm.rotation.x=-1.17
	if stage==0 and practice>0:g.rooms.fridge.rotation.y=-1.61*sin(PI*practice/1.2)
	if stage==1 and practice>0:g.rooms.flow=.18
	blade.visible=stage==2 and practice>0
	if blade.visible:blade.position=Vector3(.43-.76*practice,1.39+.12*cos(practice*19),.1)
	pieces.visible=stage in [3,4,5,6,7] or running
	if pieces.visible:
		var at_board=stage in [3,4]
		var parent=h.items.Tabla if at_board else h.items.Batidora
		if at_board:parent=g.mora
		if pieces.get_parent()!=parent:pieces.reparent(parent)
		var goal=Vector3(0,.56,.43) if at_board else Vector3(0,1.61,0)
		if stage==4 and practice>0:
			goal=g.mora.to_local(h.items.Batidora.to_global(Vector3(0,2.21,0)))
		pieces.position=pieces.position.lerp(goal,1.-exp(-dt*9.))
		if at_board and practice<=0:
			for arm in g.mora.limbs.slice(0,2):arm.rotation.x=-1.17
		pieces.scale=Vector3(2.4,.34,1.45) if at_board else Vector3.ONE*(maxf(.06,a.wait/4.) if running else 1.)
		if running:pieces.rotate_y(dt*15)
	smoothie.visible=stage>=6
	if smoothie.visible:
		var height=.13 if stage<8 else .41-.07*a.wait
		if stage==8 and practice>0:height*=practice/1.2
		smoothie.scale.y=maxf(.01,height)
		smoothie.position.y=1.43+height*.5

func detail_tick(dt):
	var a=g.vida.afternoon.d
	blend_tick(a,dt)
	stove.tick(dt,a)
	tick_microwave(dt)
	var active=a.recipe=="Pizza de Mora"
	var stage=int(a.stage)
	prep.visible=active and stage not in [12,13,14]
	oven_pie.visible=active and stage in [12,13,14]
	if oven_pie.visible:
		var level=4 if a.over>=20 else (3 if stage==14 and a.wait<=0 else (2 if stage==14 and a.wait<6 else (1 if stage==14 and a.wait<10 else 0)))
		crust.material_override=h.paint(["ffe0ae","ffd086","eda052","c8762f","542d29"][level])
		oven_pie.position.z=move_toward(oven_pie.position.z,.09,dt*1.5)
	else:oven_pie.position.z=1.
	for i in steam.size():
		var cloud=steam[i]
		cloud.visible=(active and stage==14 and not a.oven_off and a.wait<6) or (warm>0 and g.vida.state.plate=="servido")
		if warm>0 and cloud.visible:
			cloud.global_position=g.vida.tray.global_position+Vector3(.16*sin(i),.22+fmod(g.time*.6+i*.21,.58),.11*cos(i))
			cloud.material_override=h.paint("fffaea")
			cloud.scale=Vector3.ONE*.74
			continue
		if cloud.visible and a.hood and i>1:cloud.hide();continue
		if cloud.visible:
			var t=fmod(g.time*.73+i*.19,1.)
			cloud.position=Vector3(.22*sin(i+t*4),1.32+t,.12*cos(i))
			cloud.scale=Vector3.ONE*sin(t*PI)*(2. if a.over>=20 else 1.)
			cloud.material_override=h.paint("897887" if a.over>=20 else "fff1dd")
	for i in ingredients.size():
		var item=ingredients[i]
		item.visible=active and stage<=[0,2,2,1,1,2,7,8][i]
		item.rotation.z=sin(practice*2.62) if stage==[0,2,2,1,1,2,7,8][i] else 0.
	for i in sandwich.size():
		var layer=sandwich[i]
		var grill=i==1 and a.recipe=="Hamburguesa" and stage in [2,3,4,5]
		if i==1:
			var target=stove.pan if grill else h.items.Tabla
			if layer.get_parent()!=target:layer.reparent(target,false)
			var flip=clampf(1.-practice/1.2,0.,1.) if stage==3 and practice>0 else (1. if stage>=4 else 0.)
			layer.rotation.x=PI*flip
			layer.material_override=h.paint("c55252" if stage<3 or (stage==3 and a.wait>2.) else ("bc7146" if stage<5 or a.wait>2. else "81402c"))
			layer.position=Vector3(0,.12+.44*sin(PI*flip),0) if grill else Vector3(0,1.32,0)
		else:layer.position.y=1.23+i*.091+.14*abs(sin(practice*5.24))
		layer.visible=a.recipe=="Hamburguesa" and stage>=[6,1,7,8,8][i]
	pot.visible=a.recipe=="Fideos"
	# El bol y la torta acompañan a cualquier receta que los use.
	var cake_on=a.recipe=="Torta de frutillas"
	bowl.visible=(cake_on and stage<3) or (a.recipe=="Panqueques" and stage<2) or (a.recipe=="Helado" and stage<2) or (a.recipe=="Ensalada" and stage>1)
	if bowl.visible:
		batter.material_override=h.paint(g.chef.mix_color().to_html(false))
		batter.visible=stage>0 or practice>0
		batter.rotation.y=practice*9.
	cake.visible=cake_on and stage>=3
	if cake.visible:
		var place=h.items.Horno if stage==4 and a.wait>0 else h.items.Tabla
		if cake.get_parent()!=place:cake.reparent(place,false)
		cake.position=Vector3(0,.42,.09) if place==h.items.Horno else Vector3(0,1.21,0)
		var rise=1.-a.wait/8. if stage==4 else (0. if stage<4 else 1.)
		cake.scale=Vector3(1,lerpf(.35,1.,rise),1)
		cake.get_child(1).visible=stage>=5
		cake.get_child(2).visible=stage>=6
	var boiling=pot.visible and stage in [4,5,6,7,8]
	var counter=h.items.Horno if boiling else (h.items.Bacha if stage==3 and pot.visible else h.items.Tabla)
	if pot.get_parent()!=counter:pot.reparent(counter,false)
	pot.position=stove.center(2)+Vector3.UP*.12 if boiling else Vector3(0,1.18,0)
	broth.visible=stage>=3 and stage<9
	noodles.visible=stage>=7
	pasta_sauce.visible=stage>=10
	if pot.visible:
		if practice>0 and stage in [2,8]:g.rooms.flow=.18
		var heated=a.wait>0 and not stove.paused(a)
		broth.scale.y=.065*(1.+.46*sin(g.time*19) if heated else 1.)
		noodles.rotation.y=g.time if heated else 0.
	if prep.visible:
		var rise=1.-a.wait/9. if stage==6 else 0.
		dough.visible=stage>0
		dough.scale=Vector3(1.02,.103,.95) if stage>=7 else Vector3(.62+.31*rise,.24+.23*rise+.08*sin(practice*10),.56+.23*rise)
		dough.position.y=(dough.scale.y-.11)*.5
		sauce.visible=stage>=8
		cheese.visible=stage>=9
		utensil.visible=stage<5
		utensil.position.x=.17*sin(g.time*6)
		utensil.rotation.z=.33*cos(g.time*6)
	if practice>0:
		practice-=dt
		g.mora.limbs[0].rotation.x=-1.22+.31*sin(practice*16)
		g.mora.limbs[1].rotation.x=-1.22-.31*sin(practice*16)
		if practice<=0:
			g.vida.afternoon.advance()
			if g.sheet and a.recipe!="":
				g.close_panel()
				# Sigue sola al próximo paso: no hace falta volver al recetario.
				if a.wait<=0:prepare()

func workstation():
	var a=g.vida.afternoon.d
	if a.recipe=="Licuado":return ["Heladera","Bacha","Tabla"][a.stage] if a.stage<3 else "Batidora"
	if a.recipe=="Pizza de Mora" and a.stage in [10,11,12,13,14]:return "Horno"
	if a.recipe=="Hamburguesa" and a.stage in [1,2,3,4,5]:return "Horno"
	if a.recipe=="Fideos":
		if a.stage in [2,8]:return "Bacha"
		if a.stage in [3,4,5,6,7]:return "Horno"
	if a.recipe=="Torta de frutillas" and a.stage==3:return "Horno"
	if a.recipe=="Panqueques" and a.stage in [1,2]:return "Horno"
	if a.recipe=="Helado" and a.stage==1:return "Heladera"
	if a.recipe=="Ensalada" and a.stage==0:return "Bacha"
	return "Tabla"

func prepare():
	var state=g.vida.afternoon.d
	if stove.paused(state):stove.panel();return
	if state.recipe=="" or practice>0 or state.wait>0 or g.chef.active():return
	if state.over>=20:g.vida.afternoon.advance();return
	g.close_panel()
	var stage=g.vida.afternoon.d.stage
	g.wake()
	if not g.mora.go(g.city.sections[workstation()]):g.say("Despejá el camino");return
	g.busy="Preparar pizza"
