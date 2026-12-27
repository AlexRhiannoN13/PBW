extends "res://esqueleto.gd"
# Luma, la perrita de Mora (modelos/luma_nueva.glb). Camina en diagonal, se sienta sola cuando espera,
# se acuesta a dormir, jadea al correr y mueve la cola y las orejas.
const MODELO="res://modelos/luma_nueva.glb"
const K=1.15
var body
var head
var eyes
var tail
var collar
var limbs=[]
var espera=0.
var sentada=0.
var echada=0.
var oreja=0.
var oreja_v=0.
static func crear(parent):
	var t=new()
	t.name="Titere"
	t.montar(parent)
	return t
func montar(parent):
	body=nodo(parent,"Cadera",Vector3.ZERO)
	parent.add_child(self)
	cargar(MODELO,K)
	body.position=reposo.Cadera.origin*K
	head=nodo(body,"Cabeza",reposo.Cabeza.origin*K-body.position)
	eyes=nodo(head,"Ojos",Vector3.ZERO)
	tail=nodo(body,"Cola",Vector3.ZERO)
	# Siguen a los huesos: ahí se cuelgan moños, collares y gorros.
	collar=nodo(self,"Cuello",Vector3.ZERO)
	nodo(self,"Frente",Vector3.ZERO)
	for k in ["Brazo","Brazo2","Pierna","Pierna2"]:limbs.append(nodo(body,k,Vector3.ZERO))
func seguir(n,k,g):
	n.transform=Transform3D(g[k].basis*reposo[k].basis.inverse(),g[k].origin*K)
func acomodar(dt,estado,marcha,rapido,t):
	var quieta=marcha<.05 and estado in ["","Mimos"]
	espera=espera+dt if quieta else 0.
	sentada=move_toward(sentada,1. if estado=="Sentarse" or quieta and espera>1.6 else 0.,dt*3.2)
	echada=move_toward(echada,1. if estado=="Dormir" else 0.,dt*2.4)
	var d=smoothstep(0.,1.,echada)
	var s=smoothstep(0.,1.,sentada)*(1.-d)
	var X=Vector3.RIGHT
	var turn=body.basis.orthonormalized()
	var lift=body.position-reposo.Cadera.origin*K
	var g={}
	var root=reposo.Cadera.origin
	var base=Transform3D(turn,root+lift/K+Vector3.DOWN*(.05*s+.105*d))*Transform3D(Basis.IDENTITY,-root)
	for k in orden:g[k]=base*reposo[k]
	var x=turn*X
	doblar(g,"Cadera",x,deg_to_rad(-38.)*s)
	for i in 4:
		var e="_D" if i%2==0 else "_I"
		var a=limbs[i].rotation.x*(1.-s)*(1.-d)
		if i<2:
			doblar(g,"Pata_del"+e,x,a+deg_to_rad(38.*s-66.*d))
			doblar(g,"Codo"+e,x,-maxf(0.,-a)*.7-deg_to_rad(22.)*d)
			doblar(g,"Mano"+e,x,maxf(0.,-a)*.5+deg_to_rad(62.)*d)
		else:
			doblar(g,"Pata_tras"+e,x,a+deg_to_rad(-55.*s-72.*d))
			doblar(g,"Rodilla"+e,x,maxf(0.,a)*.8+deg_to_rad(75.*s+58.*d))
			doblar(g,"Pie"+e,x,deg_to_rad(18.*s-40.*d))
	var hr=turn*Basis.from_euler(head.rotation)*turn.inverse()
	doblar(g,"Cuello",x,deg_to_rad(30.*s+16.*d)+minf(0.,-head.rotation.x)*.0)
	girar(g,"Cabeza",hr)
	# Al comer baja todo el cuello hasta el plato.
	if estado=="Comer":doblar(g,"Cuello",x,.75)
	var wag=tail.rotation.z*(1.-.85*d)
	doblar(g,"Cola_1",turn*Vector3.UP,wag*.8)
	doblar(g,"Cola_2",turn*Vector3.UP,wag*.6)
	# Las orejas rebotan con el paso.
	var pull=.34*absf(sin(t*9.))*marcha+.5*rapido+body.rotation.z*.4
	var left=minf(dt,.1)
	while left>0.:
		var h=minf(left,.02)
		oreja_v+=((pull-oreja)*90.-oreja_v*8.)*h
		oreja+=oreja_v*h
		left-=h
	var z=g.Cabeza.basis*reposo.Cabeza.basis.inverse()*Vector3.BACK
	doblar(g,"Oreja_I",z,clampf(oreja,-.2,.9))
	doblar(g,"Oreja_D",z,-clampf(oreja,-.2,.9))
	var jadeo=maxf(rapido,1. if estado=="Mimos" else 0.)
	doblar(g,"Mandibula",x,deg_to_rad(13.)*jadeo*(.75+.25*sin(t*16.)))
	aplicar(g)
	seguir(collar,"Cuello",g)
	seguir(get_node("Frente"),"Cabeza",g)
	for k in meta:meta[k]=0.
	if estado=="Mimos":meta.Feliz=1.
	elif estado=="Dormir" or eyes.scale.y<.5:meta.Parpadeo=1.
	if estado=="Comer":meta.Boca_abierta=.5+.5*sin(t*12.)
	mezclar(dt)
