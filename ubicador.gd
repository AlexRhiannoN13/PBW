extends RefCounted
# Revisa lo que trae una partida contra el mundo actual, sea cual sea su tamaño.
# Lo que está en un lugar válido queda exactamente igual. Lo demás va al lugar libre más cercano.
const Bounds=preload("res://limites.gd")
var g
var h
var moved=[]

func radius(k):return .61 if k in ["Puf","Mesa","Nido","Maceta"] else .19

func half_size(n,w):
	for pair in h.blocks:
		if pair[0]==n:return pair[1]*.5
	return Vector2.ONE*w*.5

func doorway(p,margin):
	for door in g.world.doors:
		var d=p-door[0].global_position
		# El hueco de la puerta y el paso a cada lado.
		var local=d.rotated(Vector3.UP,-door[0].global_rotation.y)
		if absf(local.x)<.62+margin and absf(local.z)<.85+margin:return true
	return false

func clear(n,p,margin):
	return h.allowed(p,n,margin) and not doorway(p,margin)

# Busca en anillos, así el objeto queda en el mismo sector y no salta por el mapa.
func nearest(p,test,reach=14.):
	if not (is_finite(p.x) and is_finite(p.z)):p=Vector3.ZERO
	var r=0.
	while r<=reach:
		var steps=1 if r==0. else maxi(8,ceili(TAU*r/.35))
		var best=null
		for i in steps:
			var q=p+Vector3(cos(i*TAU/steps),0,sin(i*TAU/steps))*r
			if same_room(p,q) and test.call(q):best=q;break
		if best!=null:return best
		r+=.25
	return null

func same_room(a,b):
	if a.z>3.2 or a.z<-12.8 or absf(a.x)>30.:return true
	return b.z<3.2 and roundi(a.x/12.)==roundi(b.x/12.)

func supported(k):
	# Un juguete puede estar arriba de una mesa: no es una posición inválida.
	var p=h.items[k].position
	if k not in g.TOYS or p.y<.3:return false
	return Vector2(p.x-h.items.Mesa.position.x,p.z-h.items.Mesa.position.z).length()<.6

func objects():
	for k in g.MOVABLE:
		if k==g.held or supported(k):continue
		var n=h.items[k]
		var m=radius(k)
		if clear(n,n.position,m):continue
		var spot=nearest(n.position,func(q):return clear(n,q,m))
		if spot==null:spot=nearest(Vector3(2,0,-3),func(q):return clear(n,q,m))
		if spot==null:continue
		moved.append(k)
		for toy in g.TOYS:
			if k=="Mesa" and toy!=g.held and supported(toy):
				h.items[toy].position+=Vector3(spot.x-n.position.x,0,spot.z-n.position.z)
		n.position=Vector3(spot.x,.034,spot.z)

# Un equipo de cocina encimado con otra cosa vuelve a su lugar de fábrica.
func equipment():
	var f=g.furniture
	var added=f.nodes
	for k in f.EQUIPMENT:
		var n=h.items[k]
		var hit=h.blocks.any(func(pair):
			if pair[0]==n or pair[0] in added:return false
			var q=pair[0].global_position-n.global_position
			var half=(half_size(n,1.)+pair[1]*.5)-Vector2.ONE*.15
			return absf(q.x)<half.x and absf(q.z)<half.y)
		if not hit or f.layout[k]==f.fabrica[k]:continue
		moved.append(k)
		f.place_equipment(k,f.fabrica[k])
	if moved.size() and g.decorado.h:g.decorado.fit()

# Los muebles comprados conservan tipo, color, giro y terminación. Nunca se borran.
func furniture():
	var f=g.furniture
	for i in f.data.size():
		var d=f.data[i]
		var w=f.SIZES[int(d.k)]
		if d.get("upper",false) or w<=.5 or int(d.k) in f.FLAT:continue
		var n=f.nodes[i]
		var half=half_size(n,w)
		var fits=func(q):return free_area(q,half,n) and not doorway(q,minf(half.x,half.y))
		var p=Vector3(d.x,0,d.z)
		if fits.call(p):continue
		var spot=nearest(p,fits)
		if spot==null:continue
		moved.append(f.LIST[int(d.k)])
		for other in f.data:
			if other!=d and f.on_support(d,other):
				other.x+=spot.x-d.x
				other.z+=spot.z-d.z
		d.x=spot.x
		d.z=spot.z
		n.position=Vector3(d.x,d.y,d.z)

func free_area(p,half,skip):
	if not Bounds.inside(p,maxf(half.x,half.y)):return false
	for pair in h.blocks:
		if pair[0]==skip:continue
		var q=pair[0].global_position
		# Un roce de pocos centímetros contra el zócalo no es un error.
		if absf(p.x-q.x)<half.x+pair[1].x*.5-.06 and absf(p.z-q.z)<half.y+pair[1].y*.5-.06:return false
	return true

func actors():
	if g.house.upper or g.house.on_steps:return
	for a in [g.mora,g.luma]:
		a.rebuild()
		if h.allowed(a.position,null,.21 if a.cat else .28):continue
		var cell=a.near(a.position)
		moved.append("Luma" if a.cat else "Mora")
		a.position=Vector3(cell.x*.2,.055,cell.y*.2)

# Devuelve los nombres de lo que tuvo que mover.
func review(game):
	g=game
	h=g.home
	moved.clear()
	# Primero lo grande: así una maceta no queda pegada a un mueble que llega después.
	equipment()
	furniture()
	objects()
	actors()
	if moved.size():
		g.furniture.refresh()
	return moved
