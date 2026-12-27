extends RefCounted
# Índice horizontal del mundo. Las intersecciones precisas se calculan en espacio local.
const CELL=3.5
var cells={}
var pending=[]
var fading={}
var dirty=true
var watching=false
var recovery=1.
var last=Vector3.INF
var target=Vector3.INF
var blocked={}
var elapsed=0.
var recoveries=0

func key(p):
	return Vector2i(floori(p.x/CELL),floori(p.z/CELL))

func added(node):
	if node is MeshInstance3D:pending.append(node)

func register(g,m):
	if not is_instance_valid(m) or not m.is_inside_tree() or m.get_viewport()!=g.get_viewport():return
	if not m.mesh or g.mora.is_ancestor_of(m) or g.luma.is_ancestor_of(m):return
	var bounds=m.global_transform*m.get_aabb()
	if bounds.end.y<.18 or bounds.get_longest_axis_size()<.19:return
	var lo=key(bounds.position)
	var hi=key(bounds.end)
	for x in range(lo.x,hi.x+1):
		for z in range(lo.y,hi.y+1):
			var index=Vector2i(x,z)
			if not cells.has(index):cells[index]=[]
			cells[index].append(m)

func index_world(g):
	if not watching:
		g.get_tree().node_added.connect(added)
		watching=true
	cells.clear()
	pending.clear()
	for m in g.find_children("*","MeshInstance3D",true,false):register(g,m)
	dirty=false

func candidates(from,to):
	var result={}
	var count=maxi(1,ceili(from.distance_to(to)/CELL))
	var visited={}
	for j in count+1:
		var cell=key(from.lerp(to,float(j)/count))
		for dx in range(-1,2):
			for dz in range(-1,2):
				var spot=cell+Vector2i(dx,dz)
				if visited.has(spot):continue
				visited[spot]=true
				for m in cells.get(spot,[]):
					if is_instance_valid(m):result[m]=true
	return result

func fade(m,opacity,dt):
	if not fading.has(m):
		var original=m.material_override
		var base=m.get_active_material(0)
		var ghost=base.duplicate() if base is StandardMaterial3D else StandardMaterial3D.new()
		ghost.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		ghost.depth_draw_mode=BaseMaterial3D.DEPTH_DRAW_DISABLED
		fading[m]=[original,ghost,1.,ghost.albedo_color.a]
	var pair=fading[m]
	if m.material_override!=pair[0] and m.material_override!=pair[1]:
		fading.erase(m)
		return
	pair[2]=move_toward(pair[2],opacity,dt*(8. if opacity<1. else 3.8))
	if pair[2]>=1.:
		m.material_override=pair[0]
		fading.erase(m)
	else:
		pair[1].albedo_color.a=pair[3]*pair[2]
		m.material_override=pair[1]

func update(g,eyes,dt):
	var origin=g.cam.global_position
	var focus=g.mora.global_position+Vector3.UP*.95
	var skip=eyes or g.free_cam
	elapsed+=dt
	if not watching or dirty:index_world(g)
	if pending.size():
		for m in pending:register(g,m)
		pending.clear()
		elapsed=1.
	if skip:
		blocked.clear()
		last=Vector3.INF
		recovery=1.
	elif last.distance_squared_to(origin)>.0004 or target.distance_squared_to(focus)>.0004 or elapsed>.13 or recovery<1.:
		last=origin
		target=focus
		elapsed=0.
		blocked.clear()
		var near=[]
		var sight=origin-focus
		var normal=sight.normalized()
		var distance=sight.length()
		var safe=1.
		var samples=[focus,focus+Vector3.UP*.59,focus-Vector3.UP*.54]
		var lateral=g.cam.global_basis.x*.32
		samples.append(focus+lateral)
		samples.append(focus-lateral)
		var bounds=AABB(origin,Vector3.ZERO).expand(focus).grow(.8)
		for m in candidates(origin,focus):
			if not m.is_visible_in_tree() or not m.mesh or m.layers==0:continue
			var trans=m.global_transform
			var box=m.get_aabb()
			var world=trans*box
			if not bounds.intersects(world) or world.end.y<g.mora.position.y+.15:continue
			if absf(trans.basis.determinant())<.000001:continue
			var inv=trans.affine_inverse()
			var local=inv*origin
			if world.grow(.14).has_point(origin):near.append(world.grow(.18))
			var hits=0
			var sphere=m.mesh is SphereMesh
			for point in samples:
				var endpoint=inv*(point+normal*minf(.27,distance*.15))
				if sphere:
					var on_ray=Geometry3D.get_closest_point_to_segment(box.get_center(),local,endpoint)
					if ((on_ray-box.get_center())/box.size).length_squared()<=.25:hits+=1
				elif box.intersects_segment(local,endpoint)!=null:hits+=1
			if hits>0:
				var weight=.055 if hits>=3 else .22
				if world.end.y<focus.y+.1:weight=maxf(weight,.48)
				blocked[m]=weight
				if hits==5 and not m.get_active_material(0) is StandardMaterial3D:near.append(world.grow(.18))
		if near.size() and distance>2.:
			for box in near:
				var hit=box.intersects_segment(focus,origin)
				if hit!=null:safe=minf(safe,clampf((hit.distance_to(focus)-.15)/distance,1.55/distance,1.))
			if safe<recovery:recoveries+=1
		recovery=minf(safe,move_toward(recovery,1.,dt*1.6))
	if recovery<1.:
		g.cam.global_position=focus.lerp(origin,recovery)
		g.cam.look_at(focus)
	for m in fading.keys():
		if not is_instance_valid(m):fading.erase(m)
		elif not blocked.has(m):fade(m,1.,dt)
	for m in blocked:
		if is_instance_valid(m):fade(m,blocked[m],dt)
