extends RefCounted
# Único responsable de lo que se interpone entre la cámara y Mora.
# El mundo se divide en unidades: el objeto completo más grande que no sea un contenedor.
# La división sale de la geometría. No hay listas de nombres. Un nodo puede declarar
# set_meta("oclusion","unidad") o set_meta("oclusion","contenedor") cuando su forma no alcanza.
const CELL=3.5
const GHOST=.08
# Un techo, un frente o una copa suman muchas capas: juntas forman un velo encima de Mora.
# La estructura se abre del todo, como en una casa de muñecas; lo compuesto queda apenas insinuado.
const GHOST_STRUCTURE=0.
const GHOST_COMPOUND=.04
const LEVELS=25
const ENTER=.16
const LEAVE=.07
const ENTER_STRUCTURE=.1
const LEAVE_STRUCTURE=.04
const HOLD=.35
const HEAD=9
const TORSO=6
const LEGS=4
const CRISTAL=preload("res://cristal.gdshader")

class Unit:
	var root
	var parts=[]
	var labels=[]
	var batch
	var index=-1
	var proxy
	var place
	var box=AABB()
	var pose=Transform3D.IDENTITY
	var structure=false
	var mobile=false
	var opacity=1.
	var target=1.
	var idle=0.
	var level=LEVELS
	var saved={}
	var shades={}
	var spots=[]
	var dismissed=false

var units={}
var batches=[]
var owner_of={}
var containers={}
var cells={}
var mobile={}
var active={}
var ghosts={}
var pending=[]
var proxies={}
var watching=false
var dirty=true
var clock=0.
var now=0.
var cursor=0
var roster=[]
var last=Vector3.INF
var target=Vector3.INF
var head_box
# Forma real de cada malla propia. La caja que la envuelve miente: una laguna no es un bloque.
var forms={}
var warm=[]
var samples=[]
var coverage={}
var game

# Índice

var keep=null
func start(g):
	game=g
	if not watching:
		g.get_tree().node_added.connect(added)
		watching=true
	restore_all()
	for table in [units,owner_of,containers,cells,mobile,active,ghosts]:table.clear()
	batches.clear()
	pending.clear()
	head_box=null
	containers[g]=true
	for child in g.get_children():classify(child)
	roster=units.values()
	warm.clear()
	for u in roster:
		for part in u.parts:
			if part.mesh is ArrayMesh and not forms.has(part.mesh) and not part.mesh in warm:warm.append(part.mesh)
	dirty=false

func added(node):
	if node is Node3D and not proxies.has(node):pending.append(node)

func excluded(node):
	return node==game.mora or node==game.luma or node==game.cam or node is Light3D or node is AudioStreamPlayer3D or node.get_viewport()!=game.get_viewport()

func meshes(node):
	var out=node.find_children("*","MeshInstance3D",true,false)
	if node is MeshInstance3D:out.append(node)
	return out

func bounds(node):
	var out=AABB()
	var empty=true
	for m in meshes(node):
		if not m.mesh:continue
		var b=m.global_transform*m.get_aabb()
		if empty:out=b;empty=false
		else:out=out.merge(b)
	return out

func contains_world(node,box):
	var mark=node.get_meta("oclusion","")
	if mark!="":return mark=="contenedor"
	if node is MeshInstance3D:return false
	var wide=maxf(box.size.x,box.size.z)
	var narrow=minf(box.size.x,box.size.z)
	if wide>17.8 and narrow>3.5:return true
	# Un edificio con varias caras propias se resuelve cara por cara.
	var large=0
	for child in node.get_children():
		if child is Node3D and not child is MeshInstance3D and child.get_child_count():
			if bounds(child).get_longest_axis_size()>5.:large+=1
	return large>1

func classify(node):
	if not node is Node3D or proxies.has(node) or excluded(node):return
	if node is MultiMeshInstance3D:
		split_batch(node)
		return
	if not node is MeshInstance3D and not node is Label3D and node.get_child_count()==0:return
	var box=bounds(node)
	if contains_world(node,box):
		containers[node]=true
		for child in node.get_children():classify(child)
		return
	if box.get_longest_axis_size()<.19:return
	build(node,box)

func build(node,box):
	forget(node)
	var u=Unit.new()
	u.root=node
	for m in meshes(node):
		if not m.mesh:continue
		if owner_of.has(m):owner_of[m].parts.erase(m)
		u.parts.append(m)
		owner_of[m]=u
	u.labels=node.find_children("*","Label3D",true,false)
	u.structure=node.get_meta("oclusion","")=="unidad" or (box.size.y>2.4 and maxf(box.size.x,box.size.z)>5.)
	u.box=box
	u.pose=node.global_transform
	units[node]=u
	roster.append(u)
	place_unit(u)
	return u

func forget(node):
	if not units.has(node):return
	var u=units[node]
	u.opacity=1.
	apply(u)
	unplace(u)
	units.erase(node)
	active.erase(u)
	mobile.erase(u)
	roster.erase(u)

func split_batch(m):
	if batches.has(m):return
	batches.append(m)
	var mm=m.multimesh
	var mesh_box=mm.mesh.get_aabb()
	for i in mm.instance_count:
		var u=Unit.new()
		u.root=m
		u.batch=m
		u.index=i
		u.place=mm.get_instance_transform(i)
		u.pose=m.global_transform*u.place
		u.box=u.pose*mesh_box
		if u.box.get_longest_axis_size()<.19:continue
		place_unit(u)

func key(p):
	return Vector2i(floori(p.x/CELL),floori(p.z/CELL))

func place_unit(u):
	var lo=key(u.box.position)
	var hi=key(u.box.end)
	for x in range(lo.x,hi.x+1):
		for z in range(lo.y,hi.y+1):
			var spot=Vector2i(x,z)
			if not cells.has(spot):cells[spot]={}
			cells[spot][u]=true
			u.spots.append(spot)

func unplace(u):
	for spot in u.spots:cells[spot].erase(u)
	u.spots.clear()

func attach():
	# Lo que entra a la escena se suma a su objeto sin reconstruir el mundo.
	var roots={}
	for node in pending:
		if not is_instance_valid(node) or not node.is_inside_tree():continue
		for m in meshes(node):
			if owner_of.has(m):
				owner_of[m].parts.erase(m)
				owner_of.erase(m)
		var top=node
		var foreign=false
		while top!=null and top!=game:
			if excluded(top):foreign=true;break
			var parent=top.get_parent()
			if containers.has(parent) or parent==game:break
			top=parent
		if foreign:
			forget(node)
			continue
		if top!=null and top is Node3D and top!=game:roots[top]=true
	pending.clear()
	for top in roots:
		if containers.has(top):continue
		var box=bounds(top)
		if units.has(top):build(top,box)
		else:classify(top)

func settle():
	# Revisión rotativa de objetos que cambiaron de lugar.
	for i in mini(24,roster.size()):
		cursor=(cursor+1)%roster.size()
		var u=roster[cursor]
		if not is_instance_valid(u.root):
			unplace(u)
			units.erase(u.root)
			active.erase(u)
			mobile.erase(u)
			roster.remove_at(cursor)
			if roster.is_empty():return
			cursor%=roster.size()
			continue
		if u.root.is_inside_tree() and u.root.global_transform!=u.pose:
			mobile[u]=now+4.
			relocate(u)
	for u in mobile.keys():
		if not is_instance_valid(u.root) or not u.root.is_inside_tree():mobile.erase(u);continue
		if u.root.global_transform!=u.pose:
			mobile[u]=now+4.
			relocate(u)
		elif now>mobile[u]:mobile.erase(u)

func relocate(u):
	var pose=u.root.global_transform
	var change=pose*u.pose.affine_inverse()
	unplace(u)
	u.box=change*u.box
	if change.basis!=Basis.IDENTITY:u.box=bounds(u.root)
	u.pose=pose
	place_unit(u)

# Silueta

func silhouette(g):
	var m=g.mora
	if head_box==null and not m.cat:head_box=m.Modelo.CAJA
	if head_box==null:
		var inverse=m.head.global_transform.affine_inverse()
		for part in m.head.find_children("*","MeshInstance3D",true,false):
			if not part.mesh:continue
			var b=(inverse*part.global_transform)*part.get_aabb()
			head_box=b if head_box==null else head_box.merge(b)
		if head_box==null:head_box=AABB(Vector3.ONE*-.4,Vector3.ONE*.8)
	var right=g.cam.global_basis.x
	var up=g.cam.global_basis.y
	var center=m.head.global_transform*head_box.get_center()
	var scale=m.head.global_basis.get_scale()
	var wide=head_box.size.x*scale.x*.41
	var tall=head_box.size.y*scale.y*.38
	samples.clear()
	for y in [-1.,0.,1.]:
		for x in [-1.,0.,1.]:samples.append(center+right*wide*x+up*tall*y)
	var hip=m.body.global_position
	for u in [.62,1.]:
		for x in [-1.,0.,1.]:samples.append(center.lerp(hip,u)+right*.26*x)
	for limb in m.limbs.slice(2,4):
		var knee=limb.global_transform*Vector3(0,-.12,0)
		samples.append(knee)
		samples.append(limb.global_transform*Vector3(0,-.34,.02))
	return center

func weigh(mask):
	var h=0
	var t=0
	var l=0
	for i in HEAD:h+=mask>>i&1
	for i in TORSO:t+=mask>>(HEAD+i)&1
	for i in LEGS:l+=mask>>(HEAD+TORSO+i)&1
	return .5*h/HEAD+.35*t/TORSO+.15*l/LEGS

func see_through(part):
	var mat=part.material_override
	return mat is ShaderMaterial and mat.shader==CRISTAL or mat is BaseMaterial3D and mat.transparency!=BaseMaterial3D.TRANSPARENCY_DISABLED

# Los triángulos de una malla, listos para tirarles rayos. Se preparan una sola vez.
func form(mesh):
	if not forms.has(mesh):forms[mesh]=mesh.generate_triangle_mesh()
	return forms[mesh]

# Lo que sostiene a Mora acostada o sentada no la tapa: es donde está.
func holds(u,g):
	return (g.rest or g.mora.state in ["Dormir","Sentarse"]) and stands(u,g.mora.global_position)

func strike(mesh,box,transform,origin,ends,mask,axis,reach):
	var middle=transform*box.get_center()
	var radius=(transform.basis.get_scale()*box.size).length()*.5
	if Geometry3D.get_closest_point_to_segment(middle,origin,axis).distance_to(middle)>radius+reach:return mask
	if absf(transform.basis.determinant())<.000001:return mask
	var inverse=transform.affine_inverse()
	var from=inverse*origin
	var round_shape=mesh is SphereMesh
	var shape=null
	for i in ends.size():
		if mask>>i&1:continue
		var to=inverse*ends[i]
		if round_shape:
			var spot=Geometry3D.get_closest_point_to_segment(box.get_center(),from,to)
			if ((spot-box.get_center())/box.size).length_squared()<=.25:mask|=1<<i
		elif box.intersects_segment(from,to)!=null:
			if mesh is ArrayMesh:
				if shape==null:shape=form(mesh)
				if shape!=null and shape.intersect_segment(from,to).is_empty():continue
			mask|=1<<i
	return mask

func cover(u,origin,ends,axis,feet,reach=1.1):
	var mask=0
	if u.batch:
		return strike(u.batch.multimesh.mesh,u.batch.multimesh.mesh.get_aabb(),u.pose,origin,ends,0,axis,reach)
	var full=(1<<ends.size())-1
	for part in u.parts:
		if not is_instance_valid(part) or part.layers==0 or not part.mesh or not part.is_visible_in_tree():continue
		if not u.saved.has(part) and see_through(part):continue
		var transform=part.global_transform
		var box=part.get_aabb()
		# Lo que queda debajo de los pies es piso.
		if (transform*box).end.y<feet+.2:continue
		mask=strike(part.mesh,box,transform,origin,ends,mask,axis,reach)
		if mask==full:break
	return mask

# ¿Hay algo de esta unidad justo encima? Una enredadera que cuelga hasta el piso no cambia que el techo sea techo.
func roofs(u,p):
	var box=u.box
	if box.end.y<p.y+1.6 or p.x<box.position.x or p.x>box.end.x or p.z<box.position.z or p.z>box.end.z:return false
	if box.position.y>p.y+1.6:return true
	var low=Vector3(p.x,p.y+1.6,p.z)
	return cover(u,low,[Vector3(p.x,box.end.y+.1,p.z)],low+Vector3.UP,p.y,30.)!=0
# Está parada encima o adentro de un objeto que no es un edificio: un puente, una alfombra, un cantero.
func stands(u,p):
	return not u.structure and not u.batch and u.box.position.y<p.y+.1 and p.x>u.box.position.x and p.x<u.box.end.x and p.z>u.box.position.z and p.z<u.box.end.z

func candidates(from,to):
	var result=mobile.duplicate()
	var count=maxi(1,ceili(from.distance_to(to)/CELL))
	var visited={}
	for j in count+1:
		var cell=key(from.lerp(to,float(j)/count))
		for dx in range(-1,2):
			for dz in range(-1,2):
				var spot=cell+Vector2i(dx,dz)
				if visited.has(spot):continue
				visited[spot]=true
				result.merge(cells.get(spot,{}))
	return result

func evaluate(g):
	var origin=g.cam.global_position
	var focus=silhouette(g)
	var toward=(origin-focus).normalized()
	var gap=minf(.3,origin.distance_to(focus)*.15)
	var ends=[]
	var tube=AABB(origin,Vector3.ZERO)
	for p in samples:
		var end=p+toward*gap
		ends.append(end)
		tube=tube.expand(end)
	tube=tube.grow(.12)
	var feet=g.mora.global_position.y
	var around=[]
	var wide=AABB(origin,Vector3.ZERO)
	for i in 8:
		var p=g.mora.global_position+Vector3(sin(i*TAU/8)*3.1,.5,cos(i*TAU/8)*2.6)
		around.append(p)
		wide=wide.expand(p)
	var before=coverage
	coverage={}
	var left={}
	var union=0
	for u in candidates(origin,focus):
		if not is_instance_valid(u.root) or u.dismissed:continue
		var near=u.box.grow(.4)
		if not near.intersects(tube) and not (u.structure and (near.intersects(wide) or roofs(u,g.mora.global_position))):continue
		if not u.root.is_visible_in_tree() or holds(u,g):continue
		var mask=cover(u,origin,ends,focus,feet)
		var score=weigh(mask)
		# Un techo con Mora debajo se abre siempre, sin depender del ángulo.
		if u.structure and roofs(u,g.mora.global_position):score=1.
		var enter=ENTER_STRUCTURE if u.structure else ENTER
		var leave=LEAVE_STRUCTURE if u.structure else LEAVE
		# Una baranda que cruza por delante no alcanza para borrar el puente que la sostiene.
		if stands(u,g.mora.global_position):
			enter=.45
			leave=.3
		if u.structure and score<enter:
			# Una pared o un techo también se abre cuando tapa el lugar donde está parada.
			var hits=cover(u,origin,around,g.mora.global_position,feet,3.6)
			var count=0
			for i in 8:count+=hits>>i&1
			if count>=(2 if before.has(u) else 4):score=maxf(score,enter)
		if score>=(leave if u.target<1. else enter):coverage[u]=score
		elif score>.03 and enter<.45:
			left[u]=score
			union|=mask
	# Muchas piezas chicas juntas también pueden taparla.
	if weigh(union)>=(.25 if left.keys().any(func(u):return u.target<1.) else .35):coverage.merge(left)
	for u in coverage:
		u.target=GHOST_STRUCTURE if u.structure else GHOST_COMPOUND if not u.batch and u.parts.any(func(m):return is_instance_valid(m) and m.mesh is ArrayMesh) else GHOST
		u.idle=0.
		active[u]=true

func update(g,eyes,dt):
	if dirty or not watching:start(g)
	if pending.size():attach()
	clock+=dt
	now+=dt
	settle()
	# Las formas se preparan de a una por vez, sin que se note.
	if warm.size():form(warm.pop_back())
	if eyes or g.free_cam:
		coverage={}
		last=Vector3.INF
		for u in active:
			if not u.dismissed:u.target=1.
	else:
		var origin=g.cam.global_position
		var focus=g.mora.global_position
		var moved=last.distance_squared_to(origin)>.0004 or target.distance_squared_to(focus)>.0004
		if last==Vector3.INF or (moved and clock>=.045) or clock>=.13:
			clock=0.
			last=origin
			target=focus
			evaluate(g)
		for u in active:
			if u.dismissed or coverage.has(u):continue
			u.idle+=dt
			if u.idle>=HOLD:u.target=1.
		# Lo que Mora está usando se ve entero: la mesa donde come, el aparato donde entrena.
		if keep!=null and units.has(keep) and not units[keep].dismissed:units[keep].target=1.
	for u in active.keys():
		if not is_instance_valid(u.root):
			release(u)
			active.erase(u)
			continue
		u.opacity=move_toward(u.opacity,u.target,dt*(6. if u.target<u.opacity else 3.4))
		apply(u)
		if u.opacity>=1. and u.target>=1.:active.erase(u)

# Ocultar una planta completa usa la misma transición que el resto.
func dismiss(node,away):
	if not units.has(node):
		node.visible=not away
		return
	var u=units[node]
	if not away:node.show()
	if u.dismissed==away:return
	if away and not node.visible:u.opacity=0.
	u.dismissed=away
	u.target=0. if away else 1.
	if not away:last=Vector3.INF
	active[u]=true

# Aspecto

func ghost(base,level):
	if not ghosts.has(base):
		if ghosts.size()>900 and active.is_empty():ghosts.clear()
		ghosts[base]={}
	var table=ghosts[base]
	if not table.has(level):
		var m
		if base is ShaderMaterial and base.shader==CRISTAL:
			m=base.duplicate()
			m.set_shader_parameter("nivel",float(level)/LEVELS)
			table[level]=m
			return m
		if base is BaseMaterial3D:m=base.duplicate()
		else:
			m=StandardMaterial3D.new()
			m.albedo_color=Color("e9c9a4")
		m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		m.depth_draw_mode=BaseMaterial3D.DEPTH_DRAW_DISABLED
		m.albedo_color.a*=float(level)/LEVELS
		table[level]=m
	return table[level]

func apply(u):
	var level=LEVELS if u.opacity>=1. else clampi(roundi(u.opacity*LEVELS),0,LEVELS-1)
	if u.root is Node3D and u.dismissed:u.root.visible=level>0
	if level==u.level:
		if level<LEVELS and not u.batch:repair(u,level)
		return
	u.level=level
	if u.batch:
		apply_batch(u,level)
		return
	if level==LEVELS:
		release(u)
		return
	repair(u,level)
	for label in u.labels:
		if is_instance_valid(label):
			if not u.saved.has(label):u.saved[label]=[label.modulate.a,label.outline_modulate.a]
			label.modulate.a=u.saved[label][0]*level/LEVELS
			label.outline_modulate.a=u.saved[label][1]*level/LEVELS

func repair(u,level):
	for part in u.parts:
		if not is_instance_valid(part):continue
		var current=part.material_override
		var pair=u.saved.get(part)
		# Si otro sistema cambió el color durante la atenuación, ese es el nuevo original.
		if pair==null or current!=pair[1]:
			pair=[current,null]
			u.saved[part]=pair
		var base=pair[0] if pair[0] else part.get_active_material(0)
		var next=ghost(base,level)
		if next!=current:part.material_override=next
		pair[1]=next
		# Una pared o un techo abierto tampoco deja la habitación a oscuras.
		if u.structure:
			if not u.shades.has(part):u.shades[part]=part.cast_shadow
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if level<LEVELS*.5 else u.shades[part]

func release(u):
	for part in u.shades:
		if is_instance_valid(part):part.cast_shadow=u.shades[part]
	u.shades.clear()
	for part in u.saved:
		if not is_instance_valid(part):continue
		var pair=u.saved[part]
		if part is Label3D:
			part.modulate.a=pair[0]
			part.outline_modulate.a=pair[1]
		elif part.material_override==pair[1]:part.material_override=pair[0]
	u.saved.clear()

func apply_batch(u,level):
	var mm=u.batch.multimesh
	if level==LEVELS:
		mm.set_instance_transform(u.index,u.place)
		if is_instance_valid(u.proxy):
			proxies.erase(u.proxy)
			u.proxy.queue_free()
		u.proxy=null
		return
	if not is_instance_valid(u.proxy):
		u.proxy=MeshInstance3D.new()
		u.proxy.mesh=mm.mesh
		var mat=u.batch.material_override.duplicate()
		if mm.use_colors:
			mat.vertex_color_use_as_albedo=false
			mat.albedo_color=mm.get_instance_color(u.index).linear_to_srgb()
		u.saved["base"]=mat
		proxies[u.proxy]=true
		u.batch.add_child(u.proxy)
		u.proxy.transform=u.place
		mm.set_instance_transform(u.index,Transform3D(Basis.from_scale(Vector3.ONE*.00001),u.place.origin))
	u.proxy.material_override=ghost(u.saved["base"],level)

func restore_all():
	for u in active:
		u.opacity=1.
		if is_instance_valid(u.root):apply(u)
	active.clear()

# Consultas

# Lo atenuado se ve a través, y también se toca a través.
func solid(part):
	var u=owner_of.get(part)
	return u==null or u.target>=.5

func unit(part):
	return owner_of.get(part)

func opacity(node):
	var u=units.get(node)
	return u.opacity if u else 1.
