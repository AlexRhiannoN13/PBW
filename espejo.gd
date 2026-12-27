extends RefCounted
# A single isolated render target shares Mora's meshes and materials. The
# reflected transform includes changes in pose, outfit and hand-held props.
var view
var camera
var pairs=[]
var surfaces=[]
var last=-1.
var source
var active=-1
var refresh=true
var mirrored
var ground

func install(g):
	source=g.mora
	view=SubViewport.new()
	view.own_world_3d=true
	view.size=Vector2i(240,352)
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	g.add_child(view)
	camera=Camera3D.new()
	view.add_child(camera)
	camera.position=Vector3(0,1.,4.)
	camera.environment=Environment.new()
	camera.environment.background_mode=Environment.BG_COLOR
	camera.environment.background_color=Color("cae9e6")
	camera.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color=Color("fff3ed")
	camera.environment.ambient_light_energy=.85
	camera.current=true
	var light=DirectionalLight3D.new()
	view.add_child(light)
	light.rotation=Vector3(-.48,-.65,0)
	light.light_energy=.85
	ground=MeshInstance3D.new()
	ground.mesh=PlaneMesh.new()
	ground.mesh.size=Vector2(60,30)
	view.add_child(ground)
	mirrored=StandardMaterial3D.new()
	mirrored.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mirrored.albedo_texture=view.get_texture()
	source.get_tree().tree_changed.connect(invalidate)

func invalidate():
	refresh=true

# "others": lo que también se refleja, además de Mora.
func add(parent,pos,size,others=[]):
	var plate=MeshInstance3D.new()
	plate.mesh=QuadMesh.new()
	plate.mesh.size=size
	parent.add_child(plate)
	plate.position=pos
	var idle=StandardMaterial3D.new()
	idle.albedo_color=Color("b2d6d7")
	idle.metallic=.35
	plate.material_override=idle
	surfaces.append([plate,idle,others])

func sync_parts():
	var parts=source.find_children("*","MeshInstance3D",true,false)
	if active>=0:
		for n in surfaces[active][2]:
			if is_instance_valid(n):parts.append_array(n.find_children("*","MeshInstance3D",true,false))
	for i in parts.size():
		if i>=pairs.size():
			var copy=MeshInstance3D.new()
			copy.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			view.add_child(copy)
			pairs.append([null,copy])
		pairs[i][0]=parts[i]
	while pairs.size()>parts.size():pairs.pop_back()[1].queue_free()
	refresh=false

func update(g):
	var selected=-1
	var best=INF
	for i in surfaces.size():
		var plate=surfaces[i][0]
		var p=plate.global_transform.affine_inverse()*source.global_position
		var wide=plate.mesh.size.x*.5
		# Un espejo corrido refleja en todo su largo, no solo frente al centro.
		var near=plate.global_transform*Vector3(clampf(p.x,-wide,wide),0,0)
		var reach=maxf(0.,absf(p.x)-wide)+p.z*.1
		if not plate.is_visible_in_tree() or absf(p.y)>=2.6 or p.z<=0 or p.z>=13. or reach>=2. or reach>=best:continue
		var eye=plate.global_transform.affine_inverse()*g.cam.global_position
		if eye.z<.2 or not g.cam.is_position_in_frustum(near):continue
		best=reach
		selected=i
	if active!=selected:
		if active>=0:surfaces[active][0].material_override=surfaces[active][1]
		active=selected
		refresh=true
		if active>=0:
			var dimensions=surfaces[active][0].mesh.size
			var high=minf(352.,1100.*dimensions.y/dimensions.x)
			view.size=Vector2i(roundi(high*dimensions.x/dimensions.y),roundi(high))
			surfaces[active][0].material_override=mirrored
		last=-1.
	if active<0 or g.time-last<.05:return
	last=g.time
	if refresh:sync_parts()
	# Reflejo de verdad: la escena se da vuelta detrás del vidrio y se mira
	# desde el ojo de la cámara, con el espejo como ventana.
	var plate=surfaces[active][0]
	var local=plate.global_transform.affine_inverse()
	var reflection=Transform3D(Basis.FLIP_Z,Vector3.ZERO)*local
	for pair in pairs:
		var real=pair[0]
		var copy=pair[1]
		copy.visible=is_instance_valid(real) and real.is_visible_in_tree()
		if not copy.visible:continue
		copy.mesh=real.mesh
		copy.material_override=real.material_override
		# Las mallas con esqueleto se reflejan con la misma pose y la misma cara.
		if pair.size()<3 or pair[2]!=real:
			copy.skin=real.skin
			copy.skeleton=copy.get_path_to(real.get_node(real.skeleton)) if real.skin else NodePath()
			pair.resize(3)
			pair[2]=real
		for i in copy.get_blend_shape_count():copy.set_blend_shape_value(i,real.get_blend_shape_value(i))
		copy.transform=reflection*real.global_transform
	ground.position=Vector3(0,local.basis.y.y*((g.house.Y if g.house.upper else 0.)-plate.global_position.y)+.0,-15.)
	ground.material_override=g.home.paint("f0bd8a" if g.house.upper else "cfe9ea")
	var eye=local*g.cam.global_position
	camera.position=eye
	camera.set_frustum(plate.mesh.size.y,Vector2(-eye.x,-eye.y),eye.z,eye.z+34.)
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
