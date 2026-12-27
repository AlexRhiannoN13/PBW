extends "res://tarjeta.gd"
# Una góndola de verdad: se elige del estante, cae al carrito y la listita marca lo que falta.
var sector=""
var vuelos=[]
var receta=""
func setup(game):g=game
func abrir(k):
	sector=k
	vuelos.clear()
	g.vida.state.cart=true
	g.mora.rotation.y=0.
	open_card(k)
func closed():g.autofocus()
func puesto(i):return Rect2(3+(i%3)*36,3+floori(i/3.)*38,34,35)
func lista():
	if receta=="":return []
	return g.vida.afternoon.missing(receta)
func carro(i):return Vector2(120+(i%4)*9.5,82-floori(i/4.)*8.5)
func toca(p,_id):
	var v=g.vida
	var items=g.city.SECTORES[sector]
	for i in items.size():
		if puesto(i).has_point(p):
			if v.add(sector,items[i]):
				vuelos.append([items[i],puesto(i).get_center()+Vector2(0,-4),0.])
				g.mora.pose("Agarrar",.4)
			return
	# Tocar el carrito devuelve lo último.
	if Rect2(116,48,44,30).has_point(p) and not v.state.basket.is_empty():v.undo(sector)
	elif Rect2(3,82,104,17).has_point(p) and not v.state.basket.is_empty():
		leave()
		v.cash()
func late(dt):
	for i in range(vuelos.size()-1,-1,-1):
		vuelos[i][2]+=dt*2.2
		if vuelos[i][2]>=1.:
			burst(Vector2(136,62),6)
			vuelos.remove_at(i)
	for i in 2:g.mora.limbs[i].rotation.x=-1.6*float(vuelos.size()>0 and i==1)
func pinta():
	var v=g.vida
	var items=g.city.SECTORES[sector]
	var color=g.city.TONOS[g.city.SECTORES.keys().find(sector)%8]
	rect(0,0,111,80,color,5,true)
	for i in ceili(items.size()/3.):rect(2,29+i*38,107,5,"fff0d6",1.5)
	for i in items.size():
		var r=puesto(i)
		icon(items[i],r.get_center()+Vector2(-7,-5),16)
		icon(items[i],r.get_center()+Vector2(7,-5),16)
		icon(items[i],r.get_center()+Vector2(0,-3),20)
		rect(r.position.x+8,r.end.y-8,18,8,"ffffff",2,true)
		text("$"+str(v.afternoon.price(items[i])),Vector2(r.position.x+17,r.end.y-4),5.4)
	# Listita de la receta elegida.
	var need=lista()
	rect(115,0,45,42,"fffdf0",4,true)
	if receta=="":icon("Recetario",Vector2(137,21),26)
	else:
		icon(receta,Vector2(137,8),13)
		var have=v.state.basket.duplicate()
		for i in mini(6,need.size()):
			var p=Vector2(123+(i%3)*14,22+floori(i/3.)*13)
			icon(need[i],p,11)
			if need[i] in have:
				have.erase(need[i])
				dot(p+Vector2(4,4),3.,"3fbf83")
		if need.is_empty():star(Vector2(137,27),9,"ffbe4d")
	# Carrito
	var n=v.state.basket.size()
	for i in mini(12,n):icon(v.state.basket[n-1-i],Vector2(122+(i%4)*10,69-floori(i/4.)*8),10.5)
	poly([Vector2(115,60),Vector2(160,60),Vector2(155,79),Vector2(120,79)],Color("8bb8c5bb"))
	for i in 5:line(Vector2(120+i*9,60),Vector2(122+i*8,79),"ffffff",.8)
	line(Vector2(113,54),Vector2(117,62),"ed697d",2.4)
	for s in [0,1]:ring(Vector2(125+s*25,84),3.4,"5a3f8c")
	rect(130,89,20,10,"ff8fa8",5)
	text(str(n),Vector2(140,94.4),7,"ffffff")
	rect(3,82,104,17,"96ebce" if n else "e6e0ee",7,n>0)
	icon("Tarjeta",Vector2(20,90.5),14)
	text("Ir a la caja   $"+str(v.afternoon.total()),Vector2(66,90.5),7.4)
	for f in vuelos:icon(f[0],f[1].lerp(Vector2(136,62),smoothstep(0.,1.,f[2]))+Vector2(0,-26*sin(PI*f[2])),18)
