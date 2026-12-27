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
	mirrored=StandardMaterial3D.new()
	mirrored.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mirrored.albedo_texture=view.get_texture()
	source.get_tree().tree_changed.connect(invalidate)

func invalidate():
	refresh=true

func add(parent,pos,size):
	var plate=MeshInstance3D.new()
	plate.mesh=QuadMesh.new()
	plate.mesh.size=size
	parent.add_child(plate)
	plate.position=pos
	var idle=StandardMaterial3D.new()
	idle.albedo_color=Color("b2d6d7")
	idle.metallic=.35
	plate.material_override=idle
	surfaces.append([plate,idle])

func sync_parts():
	var parts=source.find_children("*","MeshInstance3D",true,false)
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
		var p=source.global_position-plate.global_position
		var wide=plate.mesh.size.x*.5
		# Un espejo corrido refleja en todo su largo, no solo frente al centro.
		var near=plate.global_position+Vector3(clampf(p.x,-wide,wide),0,0)
		var reach=absf(p.x)-wide
		if plate.is_visible_in_tree() and absf(p.y)<2.6 and reach<1.6 and p.z>0 and p.z<9. and reach<best and g.cam.is_position_in_frustum(near):
			best=reach
			selected=i
	if active!=selected:
		if active>=0:surfaces[active][0].material_override=surfaces[active][1]
		active=selected
		if active>=0:
			var dimensions=surfaces[active][0].mesh.size
			view.size=Vector2i(roundi(352.*dimensions.x/dimensions.y),352)
			surfaces[active][0].material_override=mirrored
		last=-1.
	if active<0 or g.time-last<.05:return
	last=g.time
	if refresh:sync_parts()
	var plate=surfaces[active][0]
	var offset=source.global_position-plate.global_position
	var focus=source.global_position
	focus.x-=offset.x*(.35 if plate.mesh.size.x<2. else .85)
	var reflection=Transform3D(Basis.FLIP_Z,Vector3.ZERO).translated_local(-focus)
	for pair in pairs:
		var real=pair[0]
		var copy=pair[1]
		copy.visible=real.is_visible_in_tree()
		if not copy.visible:continue
		copy.mesh=real.mesh
		copy.material_override=real.material_override
		copy.transform=reflection*real.global_transform
	camera.set_orthogonal((2.18+.17*offset.z)*maxf(1.,plate.mesh.size.y/plate.mesh.size.x*.64),.05,10.)
	view.render_target_update_mode=SubViewport.UPDATE_ONCE
