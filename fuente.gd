extends RefCounted
# Fuente de la plaza: tres platos torneados, agua que cae y corre, chorros cruzados, luces y un deseo con moneda.
const V=preload("res://viviendas.gd")
const Gondolas=preload("res://gondolas.gd")
const LUGAR=Vector3(-5,0,28)
const FIESTA=11.
var g
var n
var chorros
var pluma
var moneda
var gotas=[]
var mats=[]
var fiesta=0.
var brillo=0.
var vuelo=0.
var desde=Vector3.ZERO
static func armar():
	V.empezar(Gondolas.FICHA)
	var m=V.m
	var piedra="f3dfd2"
	var lila="b9a0e0"
	# Vereda redonda de dos tonos alrededor.
	m.torno([Vector2(2.5,0),Vector2(2.5,.03),Vector2(0,.03)],"e3cdea")
	m.torno([Vector2(2.28,.03),Vector2(2.28,.042),Vector2(0,.042)],"fbeee0")
	for i in 20:
		var a=i*TAU/20.
		m.bola(cos(a)*2.05,.04,sin(a)*2.05,.42,.02,.26,["f7cfdc","d8c9f3","cfeadf"][i%3],Vector3(0,-a,0))
	m.torno([Vector2(1.6,.04),Vector2(1.6,.12),Vector2(1.46,.18),Vector2(1.42,.4),Vector2(1.5,.46),Vector2(1.58,.5),Vector2(1.58,.58),Vector2(1.5,.62),Vector2(1.36,.62),Vector2(1.3,.56),Vector2(1.28,.2),Vector2(0,.2)],piedra)
	m.torno([Vector2(1.61,.505),Vector2(1.61,.575)],lila)
	for i in 12:
		var a=i*TAU/12.
		var p=Vector3(cos(a)*1.45,.3,sin(a)*1.45)
		m.bola(p.x,p.y,p.z,.05,.2,.26,lila if i%2 else "f7a8c4",Vector3(0,-a,0))
	m.torno([Vector2(.4,.2),Vector2(.36,.52),Vector2(.2,.64),Vector2(.15,.8),Vector2(.17,1.04),Vector2(.3,1.14),Vector2(.6,1.27),Vector2(.71,1.36),Vector2(.7,1.42),Vector2(.62,1.42),Vector2(.56,1.34),Vector2(0,1.31)],piedra)
	m.torno([Vector2(.22,.86),Vector2(.24,.9),Vector2(.22,.94)],lila)
	m.torno([Vector2(.13,1.3),Vector2(.1,1.5),Vector2(.1,1.68),Vector2(.18,1.76),Vector2(.34,1.86),Vector2(.39,1.92),Vector2(.38,1.96),Vector2(.32,1.96),Vector2(.28,1.91),Vector2(0,1.9)],piedra)
	m.palo_v(0,2.02,0,.05,.3,lila)
	for s in 2:m.estrella(0,2.34,.0,.2*(1 if s else -1),"ffc94a",.07 if s else -.07)
	# Monedas de otros deseos y luces sumergidas.
	for i in 14:
		var a=i*2.4
		var r=.5+.7*fmod(i*.37,1.)
		m.tubo(cos(a)*r,.215,sin(a)*r,.05,.012,"ffcf4a")
	for i in 8:
		var a=(i+.5)*TAU/8.
		V.l.tubo(cos(a)*1.18,.52,sin(a)*1.18,.055,.03,"fff0c0")
	for x in [-1,1]:
		for z in [-1,1]:V.maceta(x*1.42,z*1.42,0,0.,.8)
static func extras(bin):V.pieza(bin,"fuente",armar)
func agua(parent,mesh,plano=false):
	var q=MeshInstance3D.new()
	q.mesh=mesh
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://agua_fuente.gdshader")
	mat.set_shader_parameter("plano",plano)
	q.material_override=mat
	q.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(q)
	mats.append(mat)
	return q
# Superficies con UV: una cortina que gira alrededor del eje o un chorro con forma de tubo.
static func malla(rows,cols,at):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rows+1:
		for j in cols+1:
			st.set_uv(Vector2(j/float(cols),i/float(rows)))
			st.add_vertex(at.call(j/float(cols),i/float(rows)))
	for i in rows:
		for j in cols:
			var a=i*(cols+1)+j
			for v in [a,a+cols+1,a+1,a+1,a+cols+1,a+cols+2]:st.add_index(v)
	return st.commit()
static func disco(r,y):return malla(4,36,func(u,v):return Vector3(cos(u*TAU)*r*v,y,sin(u*TAU)*r*v))
static func cortina(r0,y0,r1,y1):
	return malla(8,40,func(u,v):
		var r=lerpf(r0,r1,sqrt(v))+.018*sin(u*TAU*10.)*v
		return Vector3(cos(u*TAU)*r,lerpf(y0,y1,v*v*.75+v*.25),sin(u*TAU)*r))
static func arcos(count,from,to,peak,turn,thick):
	var st=SurfaceTool.new()
	for k in count:
		var a0=k*TAU/count
		var at=func(v):
			var a=a0+turn*v
			var r=lerpf(from.x,to.x,v)
			return Vector3(cos(a)*r,lerpf(from.y,to.y,v)+4.*peak*v*(1.-v),sin(a)*r)
		st.append_from(malla(14,6,func(u,v):
			var w=thick*(1.+.7*v)
			var side=Vector3(cos(a0+turn*v),0,sin(a0+turn*v))
			return at.call(v)+side*cos(u*TAU)*w+side.cross(Vector3.UP)*sin(u*TAU)*w),0,Transform3D())
	return st.commit()
func build(game):
	g=game
	n=g.city.prop("Fuente",LUGAR.x,LUGAR.z,3.,3.)
	V.pieza(n,"fuente",armar)
	agua(n,disco(1.3,.5),true)
	agua(n,disco(.6,1.385),true)
	agua(n,disco(.31,1.94),true)
	agua(n,cortina(.7,1.42,.92,.5))
	agua(n,cortina(.38,1.96,.52,1.385))
	var from=mats.size()
	chorros=g.city.node(n,0,.5,0)
	agua(chorros,arcos(8,Vector2(1.18,.02),Vector2(1.02,0),.62,.62,.024))
	pluma=g.city.node(n,0,1.94,0)
	agua(pluma,arcos(6,Vector2(.09,0),Vector2(.27,0),.34,.3,.016))
	for i in range(from,mats.size()):mats[i].set_shader_parameter("hilos",3.)
	moneda=MeshInstance3D.new()
	moneda.mesh=CylinderMesh.new()
	moneda.mesh.top_radius=.09
	moneda.mesh.bottom_radius=.09
	moneda.mesh.height=.025
	moneda.mesh.radial_segments=16
	moneda.material_override=g.home.paint("ffcf4a")
	g.city.add_child(moneda)
	moneda.hide()
	for i in 7:
		gotas.append(g.city.e(n,0,0,0,.08,.11,.08,"d9f7ff"))
		gotas[i].hide()
	g.luces.punto(LUGAR+Vector3(0,2.7,0),"",1.5,7.,"a9c8ff")
# Un deseo: vuela la moneda, salpica y la fuente baila en colores.
func deseo():
	desde=g.mora.position+Vector3(0,1.1,0)
	g.mora.rotation.y=atan2(LUGAR.x-desde.x,LUGAR.z-desde.z)
	g.mora.pose("Bailar",3.)
	g.world.fun=1.
	vuelo=.001
	moneda.show()
	g.say("¡Pedí un deseo!")
func tick(dt):
	if vuelo>0.:
		vuelo+=dt*1.25
		var u=minf(vuelo,1.)
		var end=LUGAR+Vector3(0,.5,0)+(desde-LUGAR).normalized()*Vector3(1.05,0,1.05)
		moneda.position=desde.lerp(end,u)+Vector3.UP*4.*.8*u*(1.-u)
		moneda.rotation.x+=dt*14.
		if vuelo>=1.:
			vuelo=0.
			moneda.hide()
			fiesta=FIESTA
			for i in 6:g.get_tree().create_timer(.13*i,false).timeout.connect(func():g.sound.note("piano",pow(2.,[0,4,7,12,16,19][i]/12.)))
	fiesta=maxf(0.,fiesta-dt)
	if g.mora.position.distance_to(LUGAR)>46.:return
	brillo=move_toward(brillo,1. if fiesta>0. else 0.,dt*1.4)
	var t=g.time
	chorros.scale=Vector3(1.,1.+.1*sin(t*1.7)+brillo*(.75+.45*sin(t*5.)),1.)
	pluma.scale=Vector3.ONE*(1.+.08*sin(t*2.3)+brillo*(.5+.3*sin(t*6.)))
	chorros.rotation.y=t*.12+brillo*sin(t*1.2)*.5
	for m in mats:m.set_shader_parameter("fiesta",brillo)
	for i in gotas.size():
		var q=gotas[i]
		q.visible=brillo>.05
		if q.visible:
			var u=fmod(t*.9+i*.31,1.)
			var a=i*.9+floorf(t*.9+i*.31)*2.1
			q.position=Vector3(cos(a)*(.4+.75*u),.5+u*(1.-u)*7.4*brillo,sin(a)*(.4+.75*u))
