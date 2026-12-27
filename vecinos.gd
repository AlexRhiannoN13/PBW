extends RefCounted
# Tarde autónoma de Nina: sale, compra una pera, paga y vuelve a una casa que existe.
var g
var activa=false
var fase="quieta"
var i=0
var espera=0.
var etapas=[]
var compra=[]
var bolsas=0
var pagado=false
var conocidos=[]
var pera
var bolsa
const CASA=Vector3(22,0,14)
const VEREDA=Vector3(9.6,0,20)
const ENTRADA=Vector3(-8,0,39)
const GONDOLA=Vector3(-16,0,44.6)
const CAJA=Vector3(1,0,38.4)
const TECHO=Vector3(14,0,25)

func setup(game):
	g=game
	empezar()

func actor() -> Array:
	for r in g.city.people:
		if r[4]=="Nina":return r
	return []

func route(a,goal):
	var m=g.mora
	var ids=m.graph.get_id_path(m.near(a[0].position),m.near(goal))
	a[1]=[]
	a[2]=0
	for id in ids:a[1].append(Vector3(id.x*.2,.055,id.y*.2))

func empezar():
	i=0
	activa=true
	fase="sale"
	compra.clear()
	bolsas=0
	pagado=false
	if pera:pera.queue_free();pera=null
	if bolsa:bolsa.queue_free();bolsa=null
	etapas=[["a_casa",CASA],["vereda",VEREDA],["entra",ENTRADA],["elige",GONDOLA],["caja",CAJA],["vuelve",CASA]]
	if g.rain:etapas.insert(0,["techo",TECHO])
	fase=etapas[0][0]
	var a=actor()
	if a.size():
		route(a,etapas[0][1])

func tick(dt):
	if not activa:return
	var a=actor()
	if a.is_empty() or etapas.is_empty():return
	var nodo=a[0]
	var meta=etapas[i][1]
	if a[1].is_empty():
		# Sin camino: o ya está en el lugar, o se vuelve a pedir. Nunca queda esperando.
		if Vector2(nodo.position.x-meta.x,nodo.position.z-meta.z).length()>.5:
			espera-=dt
			if espera<=0.:
				espera=.5
				route(a,meta)
			return
	elif nodo.position.distance_to(a[1].back())>.09:return
	a[1]=[]
	_efecto(etapas[i][0],nodo)
	if i+1<etapas.size():
		i+=1
		fase=etapas[i][0]
		route(a,etapas[i][1])
	else:
		activa=false
		fase="en_casa"

func _efecto(nombre,nodo):
	if nombre=="elige" and compra.is_empty():
		compra.append("Pera")
		pera=g.city.fruit(nodo,"Pera",.28,1.05,.25,.65)
	elif nombre=="caja" and not pagado:
		pagado=true
		bolsas=compra.size()
		if pera:pera.hide()
		bolsa=g.city.b(nodo,.32,.95,.2,.28,.34,.22,"f0c591")

func informe():
	var falta=etapas.size()-i if activa else 0
	return "Nina · %s · %s · bolsas %d · pagó %s · quedan %d"%[fase," ".join(compra) if compra.size() else "sin compra",bolsas,"sí" if pagado else "no",falta]
