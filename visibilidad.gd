extends RefCounted
# Spatial index for static geometry. Changing render layers leaves materials and navigation intact.
var cells={}
var clipped={}
var last=Vector3.INF
var target=Vector3.INF
var dirty=true
const SIZE=4.
func key(p):
	return Vector2i(floori(p.x/SIZE),floori(p.z/SIZE))
func index_world(g):
	cells.clear()
	for root in [g.home,g.city,g.world]:
		for m in root.find_children("*","MeshInstance3D",true,false):
			if g.home.items.Cama.is_ancestor_of(m):continue
			# Keep the checkout surface intact under the elevated reverse shot.
			if m.get_parent()==g.home.items.Caja and m.position.y<1.25:continue
			if not m.mesh or g.mora.is_ancestor_of(m) or g.luma.is_ancestor_of(m):continue
			var bounds=m.global_transform*m.get_aabb()
			if bounds.end.y<.28 or bounds.get_longest_axis_size()<.45:continue
			var a=key(bounds.position)
			var b=key(bounds.end)
			for x in range(a.x,b.x+1):
				for z in range(a.y,b.y+1):
					var cell=Vector2i(x,z)
					if not cells.has(cell):cells[cell]=[]
					cells[cell].append(m)
	dirty=false
func update(g,eyes):
	var p=g.mora.position
	var o=g.cam.global_position
	if not dirty and last.distance_squared_to(o)<.0001 and target.distance_squared_to(p)<.0001 and not eyes:return
	last=o
	target=p
	for m in clipped:
		if is_instance_valid(m):m.layers=clipped[m]
	clipped.clear()
	if eyes or g.free_cam or g.look.opened:
		last=Vector3.INF
		return
	if dirty:index_world(g)
	var seen={}
	var span=ceili(o.distance_to(p)/3.)+1
	for i in span+1:
		var cell=key(o.lerp(p,float(i)/span))
		for x in range(-1,2):
			for z in range(-1,2):
				var k=cell+Vector2i(x,z)
				if seen.has(k):continue
				seen[k]=true
				for m in cells.get(k,[]):
					if not is_instance_valid(m) or m.layers==0 or not m.is_visible_in_tree():continue
					var box=(m.global_transform*m.get_aabb()).grow(.09)
					if box.end.y<.26 or m==g.decor.blankets:continue
					for y in [.35,.92,1.57]:
						var to=p+Vector3.UP*y
						if box.intersects_segment(o,to.lerp(o,.035))!=null:
							clipped[m]=m.layers
							m.layers=0
							break
