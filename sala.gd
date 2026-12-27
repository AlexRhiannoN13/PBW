extends "res://tarjeta.gd"
# Cine privado: pochoclos, cartelera, luces que bajan y cortos animados.
const FILMS=["Luma al espacio","El pececito","La torta gigante","Mis dibujos"]
const LARGO=36.
const X=2.5
var film=-1
var popcorn=0
var bucket
var paper
var curtains=[]
var screen
var glow
var dim=0.
var t=0.
var seen=[]
var munch=0.
var kernels
func setup(game):
	g=game
	paper=preload("res://pelicula.gd").new()
	paper.g=g
	paper.clip_contents=true
	paper.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(paper)

func build():
	# Se arma dentro de la planta alta, con el resto de los ambientes.
	var o=g.house
	var loft=o.loft
	o.b(loft,X,1.72,-12.62,6.7,3.36,.1,"5a3568")
	for i in 12:o.b(loft,X-3.2+i*.58,1.72,-12.55,.09,3.3,.05,"754a84")
	var n=o.station("Pantalla",X,-12.1,5.4,.7,1.5)
	o.b(n,0,.18,0,5.4,.36,.7,"7a3f55")
	for i in 9:o.e(n,-2.4+i*.6,.36,.3,.14,.14,.14,"ffd982")
	o.b(n,0,1.86,-.3,4.9,2.76,.08,"ffd257")
	screen=MeshInstance3D.new()
	screen.mesh=QuadMesh.new()
	screen.mesh.size=Vector2(4.64,2.52)
	n.add_child(screen)
	screen.position=Vector3(0,1.86,-.24)
	screen.material_override=StandardMaterial3D.new()
	screen.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	screen.material_override.albedo_color=Color("d8d2ea")
	for s in [-1,1]:
		var cloth=o.node(n,s*2.42,1.86,-.12)
		for i in 5:o.e(cloth,-s*(.12+i*.24),0,0,.28,2.9,.2,["e8506a","c93a56"][i%2])
		curtains.append([cloth,s])
	o.b(n,0,3.2,-.1,5.3,.3,.3,"e8506a")
	for i in 10:o.e(n,-2.4+i*.53,3.04,.02,.5,.24,.2,["ffd257","e8506a"][i%2])
	n=o.station("Butacas",X,-7.6,4.6,1.1,1.25)
	for i in 4:
		var x=-1.65+i*1.1
		o.b(n,x,.2,0,.9,.4,.8,"7a3f55")
		o.e(n,x,.5,-.06,.98,.3,.96,"ff6f86")
		o.e(n,x,.92,.4,.98,1.04,.3,"e8506a")
	for i in 5:o.b(n,-2.2+i*1.1,.56,.02,.16,.24,.84,"ffd257")
	n=o.station("Pochoclera",5.02,-4.2,.9,.9,1.05)
	for s in [-1,1]:o.hoop(n,Vector3(s*.48,.24,.1),.22,.05,"ffd257").rotation.z=PI/2
	o.b(n,0,.62,0,.92,.66,.8,"e8506a")
	for i in 3:o.b(n,-.3+i*.3,.62,.41,.14,.66,.03,"fff6e2")
	var pane=o.b(n,0,1.3,0,.84,.72,.72,"dff6ff")
	pane.material_override=g.home.paint("dff6ff55",.1).duplicate()
	pane.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	kernels=o.node(n,0,1.,0)
	for i in 14:o.e(kernels,.28*cos(i*2.4)*sqrt(i/14.),.05+.02*(i%5),.24*sin(i*2.4)*sqrt(i/14.),.15,.13,.15,["fff6d8","ffe9a8"][i%2])
	o.b(n,0,1.74,0,1.02,.16,.9,"ffd257")
	for i in 5:o.e(n,-.4+i*.2,1.7,.46,.22,.16,.1,["fff6e2","e8506a"][i%2])
	n=o.station("Cartelera",-.35,-5.2,.5,.9,1.2)
	o.b(n,0,.9,0,1.1,1.6,.12,"ffd257")
	for i in 4:
		var frame=o.b(n,-.25+.5*(i%2),1.26-.7*floori(i/2.),.07,.44,.62,.03,["2d2a66","4fb6d8","ff9fbe","fff6e2"][i])
		if i==3:g.studio.face(n,.38,.5,frame.position+Vector3(0,0,.03))
	o.star(n,Vector3(-.25,1.26,.1),.07)
	o.e(n,.25,1.26,.1,.24,.15,.04,"ffb15e")
	o.e(n,-.25,.52,.1,.26,.16,.04,"fff6e2")
	glow=OmniLight3D.new()
	loft.add_child(glow)
	glow.position=Vector3(X,1.9,-10.4)
	glow.omni_range=6.
	glow.hide()

func use(k):
	match k:
		"Pochoclera":
			g.mora.rotation.y=PI
			g.chef.play("Pochoclos",func():
				popcorn=1
				g.say("¡A la película!")
				g.save())
		"Cartelera","Pantalla":choose()
		"Butacas":choose()
		_:return false
	return true

func choose():
	g.vida.panel("¿Qué vemos?")
	# Cada afiche es un cuadro de su propia película.
	for i in 2:
		var r=g.vida.row(i*2)
		for j in 2:
			var ix=i*2+j
			var b=g.vida.btn(r,FILMS[ix],watch.bind(ix),["d9ccff","c4ecff","ffd6e2","fff0c4"][ix])
			b.text=""
			b.custom_minimum_size=Vector2(360,212)
			var art=paper.get_script().new()
			art.g=g
			art.film=ix
			art.t=[21.,31.,13.,9.5][ix]
			art.unit=2.
			art.clip_contents=true
			art.mouse_filter=Control.MOUSE_FILTER_IGNORE
			b.add_child(art)
			art.position=Vector2(20,10)
			art.size=Vector2(320,158)
			var name_label=Label.new()
			b.add_child(name_label)
			name_label.text=FILMS[ix]
			name_label.position=Vector2(0,170)
			name_label.size=Vector2(360,36)
			name_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			name_label.add_theme_font_size_override("font_size",27)
			name_label.add_theme_color_override("font_color",Color("6a3f8c"))
			if FILMS[ix] in seen:
				var medal=TextureRect.new()
				b.add_child(medal)
				medal.texture=g.vida.icon("Estrella") if g.vida.known("Estrella") else g.signs.get_icon("Acabado")
				medal.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
				medal.position=Vector2(300,2)
				medal.size=Vector2(54,54)
				medal.mouse_filter=Control.MOUSE_FILTER_IGNORE
	if popcorn<=0:
		g.vida.btn(g.vida.row(4),"Pochoclos",func():
			g.vida.close()
			g.house.go_top("Pochoclera",g.house.goals.Pochoclera),"ffe7ab")
	g.vida.btn(g.vida.row(3),"Cerrar",g.vida.close)

func watch(i):
	g.vida.close()
	film=i
	t=0.
	munch=0.
	var o=g.house
	o.last_room=o.goals.Butacas
	o.activity="Cine privado"
	g.mora.pose("Sentarse",999.)
	g.mora.position=o.stations.Butacas.global_position+Vector3(.55,.62,-.04)
	g.mora.rotation.y=PI
	g.free_cam=false
	g.follow=true
	# Desde atrás de las butacas, mirando la pantalla con Mora.
	g.yaw=.2
	g.pitch=.24
	g.radius=7.6
	g.sight.keep=o.stations.Butacas
	proyectar(true)
	if popcorn>0:
		bucket=o.node(g.mora,0,.36,.44)
		o.b(bucket,0,.12,0,.3,.28,.26,"e8506a")
		for j in 2:o.b(bucket,-.08+j*.16,.12,.135,.07,.28,.01,"fff6e2")
		for j in 9:o.e(bucket,.1*cos(j*2.4),.28+.03*(j%3),.09*sin(j*2.4),.12,.1,.12,"fff6d8")
	open_card(FILMS[i])

# La misma película se proyecta en la pantalla de la sala.
var proyector
var copia
func proyectar(on):
	if not on:
		if proyector:proyector.render_target_update_mode=SubViewport.UPDATE_DISABLED
		screen.material_override.albedo_texture=null
		return
	if proyector==null:
		proyector=SubViewport.new()
		proyector.size=Vector2i(480,246)
		proyector.disable_3d=true
		g.add_child(proyector)
		copia=paper.get_script().new()
		copia.g=g
		copia.unit=3.
		copia.size=Vector2(480,246)
		proyector.add_child(copia)
	proyector.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	screen.material_override.albedo_texture=proyector.get_texture()
func foco():return g.house.stations.Butacas.global_position+Vector3(0,1.15,-2.) if film>=0 else null
func toca(p,_id):
	# Tocar la película la festeja; tocar el balde come pochoclos.
	if popcorn>0 and p.distance_to(Vector2(148,90))<15.:eat()
	else:burst(p,7,["ff7f96","ffd257"])
func eat():
	if munch>0. or popcorn<=0:return
	munch=1.
	g.sound.play("comer")
	g.world.food=minf(1.,g.world.food+.03)

func late(dt):
	t+=dt
	munch=maxf(0.,munch-dt*1.4)
	if popcorn>0 and fmod(t,7.)<dt:eat()
	for i in 2:
		if popcorn>0:g.mora.limbs[i].rotation.x=-1.1-(.75*sin(PI*munch) if i==1 else 0.)
	paper.film=film
	paper.t=t
	paper.queue_redraw()
	copia.film=film
	copia.t=t
	copia.queue_redraw()
	if t>=LARGO:
		if FILMS[film] not in seen:seen.append(FILMS[film])
		g.world.fun=1.
		g.world.energy=minf(1.,g.world.energy+.15)
		popcorn=0
		leave()
		g.say("¡Fin! ¡Qué linda película!")

func closed():
	film=-1
	proyectar(false)
	g.sight.keep=null
	if is_instance_valid(bucket):bucket.queue_free()
	bucket=null
	if g.house.activity=="Cine privado":g.house.end_action()
	g.autofocus()

func pinta():
	paper.position=at(Vector2(0,2))
	paper.size=Vector2(160,82)*unit
	paper.unit=unit
	rect(-2,0,164,86,"3a2350",3)
	rect(2,90,134,4,"e6d7f7",2)
	rect(2,90,134*clampf(t/LARGO,.03,1.),4,"ffbe4d",2)
	if popcorn>0:
		var p=Vector2(148,92+1.2*sin(clock*3.))
		poly([p+Vector2(-8,-5),p+Vector2(8,-5),p+Vector2(6,9),p+Vector2(-6,9)],"e8506a")
		poly([p+Vector2(-2.5,-5),p+Vector2(2.5,-5),p+Vector2(2,9),p+Vector2(-2,9)],"fff6e2")
		for i in 7:dot(p+Vector2(-6+i*2,-6-(i%2)*2),2.4,"fff6d8")

func tick(dt):
	# Las luces bajan solas y vuelven al terminar.
	var on=film>=0
	dim=move_toward(dim,1. if on else 0.,dt*.8)
	if dim>0.:
		g.home.mood.ambient_light_energy*=1.-.5*dim
		g.home.sun.light_energy*=1.-.75*dim
	glow.visible=dim>0.
	glow.light_energy=.6*dim
	glow.light_color=Color.from_hsv(fmod(g.time*.06,1.),.35,1.)
	if not g.house.upper:return
	for c in curtains:c[0].scale.x=lerpf(1.75,.55,dim)
	screen.material_override.albedo_color=Color("d8d2ea").lerp(Color.WHITE,dim)
	kernels.position.y=1.+(.03*absf(sin(g.time*9.)) if g.chef.doing("Pochoclos") else 0.)

func save():return {"pochoclos":popcorn,"vistas":seen}
func restore(d):
	popcorn=0
	seen.clear()
	if d is Dictionary:
		popcorn=1 if d.get("pochoclos",0) in [1,1.] else 0
		if d.get("vistas") is Array:
			for k in d.vistas:
				if k in FILMS and k not in seen:seen.append(k)
