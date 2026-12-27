extends RefCounted
# Fila de cualquier mostrador. Sirve igual para vecinos y para Mora: cada integrante es un
# diccionario con "n" (el nodo que camina). Nadie comparte lugar y se avanza de a uno.
var puntos=[]
var mira=Vector3.ZERO
var gente=[]
var demora=3.4
var reloj=0.
var al_atender=Callable()
var abierta=true
var nombre=""
func _init(name_now,points,face,seconds=3.4):
	nombre=name_now
	puntos=points
	mira=face
	demora=seconds
func hay_lugar():return abierta and gente.size()<puntos.size()
func entrar(a):
	if a in gente:return true
	if not hay_lugar():return false
	gente.append(a)
	return true
# El próximo lugar libre: hacia ahí camina quien todavía no está en la fila.
func cola():return puntos[mini(gente.size(),puntos.size()-1)]
func salir(a):
	if not gente.is_empty() and gente[0]==a:reloj=0.
	gente.erase(a)
func puesto(a):return gente.find(a)
func punto(a):
	var i=puesto(a)
	return puntos[i] if i>=0 else Vector3.ZERO
func en_su_lugar(a):
	var p=punto(a)
	return puesto(a)>=0 and Vector2(a.n.position.x-p.x,a.n.position.z-p.z).length()<.3
# Atiende al primero cuando ya llegó. Mora se atiende sola: "propio" frena el reloj.
func tick(dt):
	if gente.is_empty():reloj=0.;return
	var first=gente[0]
	if first.get("propio",false) or not en_su_lugar(first):return
	reloj+=dt
	if reloj>=demora:
		reloj=0.
		gente.pop_front()
		if al_atender.is_valid():al_atender.call(first)
