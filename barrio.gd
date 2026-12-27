extends Node3D
const X={"Baño":-12.,"Dormitorio":0.0,"Living":12.,"Cocina":24.,"Lavadero":-24.}
const DEST={"Lavadero":Vector3(-24.,0,0),"Baño":Vector3(-12.,0,0),"Dormitorio":Vector3.ZERO,"Living":Vector3(12.,0,0),"Cocina":Vector3(24.,0,0),"Jardín":Vector3(9.6,0,6),"Pileta":Vector3(1,0,8),"Heladería":Vector3(16,0,25)}
var h
var g
var doors=[]
var walls=[]
var rear=[]
var breeze=[]
var flowers=[]
var close_trees=[]
var garden_trees=[]
var tree_parts={}
var fade_materials={}
var opacity={}
var clouds=[]
var wet=[]
var windows=[]
var foam=[]
var sky
var moon
var sky_mat
var shower=0.
var swimming=false
var next_weather=0.
var lamps=[]
var lights_on=true
var outdoor
var canopy=[]
var scoop=0
var flavors=["Crema Oreo","Dulce de leche","Marroc","Crema con galletitas","Nevado de chocolate","Dulce de leche granizado","Bombón de maní"]
var cone
var mode=0
var energy=1.
var fun=1.
var food=1.
var care=true
var water
var stars=[]
var gate
var gift
var unlocked=false
func zone(p):
	if p.z>3.2 or p.x< -30.:return "Jardín"
	if p.x< -18.:return "Lavadero"
	return "Baño" if p.x< -6. else ("Dormitorio" if p.x<6. else ("Living" if p.x<18. else "Cocina"))
func group(parent,x,y,z):
	var n=Node3D.new()
	parent.add_child(n)
	n.position=Vector3(x,y,z)
	return n
func box(n,x,y,z,w,b,d,c):
	return h.box(n,x,y,z,w,b,d,c)
func egg(n,x,y,z,w,b,d,c):
	return h.pod(n,x,y,z,w,b,d,c)
func sign_at(n,txt,x,y,z,sz):
	var l=Label3D.new()
	l.text=txt
	l.font_size=64
	l.pixel_size=sz
	l.modulate=Color("602c58")
	l.outline_size=6
	l.outline_modulate=Color("fff4df")
	l.position=Vector3(x,y,z)
	n.add_child(l)
	return l
func solid(x,z,w,d):
	var n=group(self,x,0,z)
	h.blocks.append([n,Vector2(w,d)])
func item(k,x,z,w,d):
	var n=h.group(k,Vector3(x,0,z),w,d)
	return n
func build(game):
	g=game
	h=g.home
	h.blocks=g.rooms.obstacles.Dormitorio.duplicate()
	for r in ["Living","Cocina"]:
		var root=g.rooms.roots[r]
		root.position.x=X[r]
		for pair in g.rooms.obstacles[r]:h.blocks.append(pair)
		for k in g.rooms.key_room:
			if g.rooms.key_room[k]==r:h.items[k].reparent(h,true)
	for r in X:
		var x=X[r]
		if x!=0:interior(x,r)
		facade(x,r)
	for x in [-30.,-18.,-6.,6.,18.,30.]:
		var outer=abs(x)==30.
		var wall=group(self,x,0,0)
		walls.append(wall)
		for s in [-1,1]:
			var d=3.2 if outer else 2.13
			var z=s*(3.2-d*.5)
			if s<0:
				z-=4.8
				d+=9.6
			h.finish_part(box(wall,0,1.88,z,.14,3.76,d,"ffe2c7"),"Pared")
			h.finish_part(box(wall,0,.44,z,.18,.88,d,"d6b0c8"),"Pared")
			box(wall,0,.93,z,.22,.11,d,"fff7d9")
			solid(x,z,.14,d)
		if not outer:
			box(wall,0,3.42,0,.22,.68,2.2,"f9d0aa")
			door(wall,0,0,true)
	bath()
	outdoor=group(self,0,0,0)
	garden()
	sky=Sky.new()
	sky_mat=ProceduralSkyMaterial.new()
	sky.sky_material=sky_mat
	h.mood.sky=sky
	h.mood.background_mode=Environment.BG_SKY
	h.mood.fog_enabled=true
	h.mood.fog_density=.004
	h.mood.fog_light_color=Color("f9cfbf")
	moon=egg(self,-11,14,-34,4,4,4,"fff4cf")
	moon.material_override=moon.material_override.duplicate()
	moon.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	for i in 34:
		var n=egg(self,sin(i*4.72)*40,6+fmod(i*7.73,18),-31-fmod(i*3.9,12),.13,.13,.13,"fff4cf")
		n.material_override=moon.material_override
		stars.append(n)
	for i in 9:
		var cloud=group(self,i*9-30,7+i%4,-12-i%3*6)
		for j in 3:egg(cloud,j*1.4,1 if j==1 else 0,0,4,2.2,2,"fff7ee")
		clouds.append(cloud)
	for i in 94:
		wet.append(box(self,0,0,0,.027,.21,.027,"cceeff"))
	for a in [g.mora,g.luma]:a.rebuild()
	for i in 5:
		var n=group(self,0,0,0)
		for s in [-1,1]:
			egg(n,.092*s,0,0,.18,.19,.04,g.palette[i]).rotation.z=-s*.53
			egg(n,.069*s,-.11,0,.14,.13,.04,"fff1a2")
		breeze.append(n)
	batch()
func door(parent,x,z,side):
	var frame=group(parent,x,0,z)
	if side:frame.rotation.y=PI/2
	for s in [-1,1]:
		box(frame,s*1.05,1.56,0,.13,3.12,.23,"fff6dc")
	box(frame,0,3.05,0,2.18,.14,.24,"fff6dc")
	var hinge=group(frame,-.96,0,0)
	h.finish_part(box(hinge,.96,1.49,0,1.92,2.96,.09,"70bdae"),"Puerta")
	h.finish_part(box(hinge,.96,.76,0,1.63,1.16,.12,"a5e0cb"),"Puerta")
	for s in [-1,1]:
		egg(hinge,.96,2.09,.055*s,1.18,1.18,.048,"ffe9b8")
		egg(hinge,1.71,1.36,s*.119,.17,.17,.17,"efad42")
	doors.append([frame,hinge])
func interior(x,r):
	var n=group(self,x,0,-9.6)
	rear.append(n)
	var c={"Living":"f4bfac","Cocina":"a5d8c1","Baño":"98cfe4","Lavadero":"9ddbd4"}[r]
	for i in range(-24,16):
		h.finish_part(box(self,x,-.038,-3+i*.4,11.99,.074,.394,["f2cca7","f8d7b6","ebc19a"][i%3] if r=="Living" else ["fff2dd","fae8d2"][i%2]),"Piso")
	h.finish_part(box(n,0,.7,-3.25,12.,1.4,.15,c),"Pared")
	h.finish_part(box(n,0,3.64,-3.25,12.,.64,.15,c),"Pared")
	for s in [-1,1]:
		h.finish_part(box(n,s*3.73,2.36,-3.25,4.54,1.92,.15,c),"Pared")
		for i in 14:box(n,s*(1.58+.33*i),2.35,-3.16,.09,2.44,.025,"fff1d7")
		var pane=group(n,s*1.45,2.34,-3.17)
		windows.append([pane,s])
		var glass=box(pane,-s*.72,0,0,1.38,1.77,.024,"a0dae94c")
		glass.material_override=h.paint("a0dae94c",.12)
		glass.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		glass.material_override.metallic=.24
		h.finish_part(box(pane,-s*.72,0,0,.07,1.89,.08,"fff6db"),"Ventana")
		for j in [-1,1]:h.finish_part(box(pane,-s*.72,j*.9,0,1.47,.09,.12,"fff5db"),"Ventana")
		h.finish_part(box(pane,-s*1.42,0,0,.08,1.89,.12,"fff6db"),"Ventana")
		for j in 4:egg(n,s*(1.44+j*.14),2.37,-3,.24,2.1,.24,["e39db6","f6c6c4"][j%2])
	for y in [.09,1.35,3.34,3.93]:box(n,0,y,-3.14,11.99,.12,.21,"fff6de")
	box(n,0,1.34,-3.03,3.2,.13,.42,"ffefd7")
	for i in 12:egg(n,i*.75-4.1,3.62+.09*cos(i),-3.04,.14,.15,.13,["ffad83","fff1b4","fba3be"][i%3])
	var light=OmniLight3D.new()
	n.add_child(light)
	light.position=Vector3(0,2.7,2)
	light.omni_range=6.
	light.light_color=Color("ffcd98")
	lamps.append(light)
var panes=[]
func facade(x,r):
	var n=group(self,x,0,3.2)
	canopy.append(n)
	var entry={"Living":-2.4,"Lavadero":1.1}.get(r,0.)
	for s in [-1,1]:
		var span=4.88-s*entry
		var cx=entry+s*(1.12+span*.5)
		solid(x+cx,3.2,span,.14)
		var jamb=(span-2.2)*.5
		for side in [-1,1]:
			h.finish_part(box(n,cx+side*(1.1+jamb*.5),1.94,0,jamb,3.88,.14,"ffe4bc"),"Fachada")
			h.finish_part(box(n,cx,1.96+side*1.42,0,2.22,1.04,.14,"ffe4bc"),"Fachada")
			box(n,cx+side*1.12,1.96,.08,.12,1.93,.22,"fff8df")
			box(n,cx,1.96+side*.92,.08,2.35,.12,.22,"fff8df")
			var pane=group(n,cx+side*1.07,1.96,.12)
			panes.append([pane,side])
			var glass=box(pane,-side*.53,0,0,1.06,1.76,.04,"8ed9ed")
			var mat=h.paint("8ed9ed66",.13)
			mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
			glass.material_override=mat
			h.finish_part(box(pane,-side*.53,0,.04,1.06,.08,.08,"fff6df"),"Ventana")
			h.finish_part(box(pane,-side*1.02,0,.04,.08,1.76,.08,"fff6df"),"Ventana")
			egg(pane,-side*.94,-.15,.13,.09,.18,.1,"db9344")
		box(n,cx,1.02,.3,2.47,.28,.42,"ce8267")
		for i in 7:egg(n,cx+i*.32-.96,1.27+.08*cos(i),.36,.37,.36,.32,["fb7b87","ffc55a","76b888"][i%3])
	h.finish_part(box(n,entry,3.55,0,2.24,.9,.18,"ffd9ad"),"Fachada")
	door(n,entry,0,false)

	for s in [-1,1]:
		var roof=h.finish_part(box(n,0,5.14,-8.+s*4.02,12.03,.26,8.58,"ce6872"),"Techo")
		roof.rotation.x=s*.29
		for j in 27:
			h.finish_part(box(n,0,6.39-j*.089,-8.+s*j*.3,12.,.14,.22,"d87378"),"Techo")
func bath():
	var n=item("Bañera",-15.,-8.1,3.1,1.6)
	egg(n,0,.49,0,3.4,1.19,1.87,"fffaf3")
	egg(n,0,.89,0,2.97,.47,1.57,"80d9ea")
	for i in 14:foam.append(egg(n,sin(i*5.)*1.05,1.1,cos(i*4.)*.53,.22,.23,.22,"e9faff"))
	box(n,-1.34,1.45,0,.09,2.9,.09,"b29e8b")
	egg(n,-1.17,2.8,0,.6,.22,.51,"fac05a")
	n=item("Lavadora",-27.,-11.7,1.5,1.46)
	box(n,0,.91,0,1.5,1.82,1.46,"fff9ed")
	egg(n,0,.83,.74,1.24,1.24,.15,"61afb8")
	egg(n,0,.83,.82,.97,.97,.13,"6f7799")
	for i in 3:egg(n,-.46+i*.24,1.6,.76,.15,.15,.08,g.palette[i])
	egg(n,0,2,0,1.4,.36,1,"ffa8bb")
	n=item("Tocador",-12.,-11.97,1.8,1)
	box(n,0,.55,0,1.8,1.1,.98,"f0a6ac")
	egg(n,0,1.13,0,1.6,.3,.93,"fff5dc")
	box(n,0,2.14,-.44,1.29,1.44,.12,"ebaa63")
	egg(self,-12.,.017,-5.9,3,.05,1.76,"beaceb")
func tree(x,z,k):
	var n=group(outdoor,x,0,z)
	garden_trees.append(n)
	if z==10:close_trees.append(n)
	box(n,0,1.13,0,.4,2.37,.4,"ab705a")
	for i in 3:egg(n,(i-1)*.84,2.44+int(i==1)*.94,0,2.53,2.61,2.44,["71b590","a5cb78","e799ac","64a291"][(k+i/2)%4])
	for i in 5:egg(n,sin(i*3.91)*1.29,2.41+.55*sin(i*7),1,.35,.38,.34,["ffd77e","fff1b7","fc9592"][k%3])
func garden():
	solid(-31.2,3.2,2.4,.2)
	solid(-23.,13.4,18.8,.13)
	box(outdoor,-31.2,.48,3.2,2.4,1.1,.16,"fff0db")
	for j in 6:tree(-31,4+j*1.65,j)
	# Leave an actual opening for the pool.
	box(outdoor,5,-.18,-34.79,150,.27,80.42,"9bcd87")
	box(outdoor,5,-.18,42.79,150,.27,64.42,"9bcd87")
	box(outdoor,-36.25,-.18,8,67.5,.27,5.16,"9bcd87")
	box(outdoor,42.25,-.18,8,75.5,.27,5.16,"9bcd87")
	box(outdoor,6,-.027,14,71,.04,2,"e8d6b8")
	box(outdoor,6,-.035,17.5,90,.05,5,"8789a0")
	for i in 27:box(outdoor,-29+i*2.7,.002,17.5,1.29,.02,.14,"ffebbf")
	for i in 20:
		egg(outdoor,-47+i*5.4,0,-28,14,9+4*sin(i*8.),12,["7fae96","92bda3","a4cdb3"][i%3])
		tree(i*3.-24,-17.-i%3,i)
	for side in [-1,1]:
		for i in 8:tree((-34 if side<0 else 34),i*3-4,i)
		for i in 21:box(outdoor,(-32.4 if side<0 else 30.25),.48,i*.52+3.3,.15,1.1,.37,"ffeed2")
	for i in 115:
		var x=i*.547-32.2
		if abs(x-9.6)>1.6:box(outdoor,x,.45,13.4,.38,1,.13,"fff2da")
	for i in 10:
		egg(outdoor,9.6+.16*sin(i*4),-.016,3.97+i,2.01,.08,.98,"f7d9a6")
	for i in 46:
		var x=-14+fmod(i*7.91,37.6)
		if abs(x-9.6)<1.35:continue
		var z=12.6+.27*sin(i)
		egg(outdoor,x,.22,z,.86,.56,.76,"66ac76")
		flowers.append(egg(outdoor,x,.45,z,.3,.27,.26,g.palette[i%5]))
	for x in [-12.,6.3,12.8,23.65]:
		tree(x,10,2)
		solid(x,10,.53,.53)
		box(outdoor,x,.88,5,.1,1.76,.1,"866276")
		var lamp=egg(outdoor,x,1.85,5,.54,.57,.54,"ffea9f")
		lamp.material_override=moon_mat()
		solid(x,5,.17,.17)
	water=box(outdoor,1,.068,8,7.08,.018,5.18,"56c9d6")
	water.material_override=h.paint("5cd5e7",.18)

	cone=group(g.mora,.33,.72,.44)
	var mesh=MeshInstance3D.new()
	mesh.mesh=CylinderMesh.new()
	mesh.mesh.top_radius=.12
	mesh.mesh.bottom_radius=.012
	mesh.mesh.height=.32
	mesh.material_override=h.paint("dfa062")
	cone.add_child(mesh)
	egg(cone,0,.22,0,.31,.31,.31,"fff4dd")
	cone.hide()
	gift=item("Estrella",-6,8,.67,.67)
	box(gift,0,.37,0,.74,.74,.74,"bc94eb")
	for i in 2:box(gift,0,.38,0,.16,.8,.8,"ffe196").rotation.y=i*PI/2
	for s in [-1,1]:egg(gift,s*.14,.89,0,.39,.22,.26,"ffde85").rotation.z=.35*s
func moon_mat():
	var m=h.paint("ffec9a",.54)
	m.emission_enabled=true
	m.emission=Color("ffce72")
	return m
func interact(k):
	match k:
		"Heladería":g.options("¿De qué gusto?",flavors)
		"Tocador":g.act("Ropa")
		"Bañera":
			shower=5.
			g.mora.position=Vector3(-15.,.55,-8.1)
			g.mora.pose("Sentarse",5)
			g.sound.play("lluvia")
			energy=1.
			g.say("¡Baño de burbujas!")
		"Lavadora":
			g.create_tween().tween_property(h.items[k].get_child(2),"rotation:z",TAU*3,2.).as_relative()
			g.sound.play("lluvia")
			g.say("¡Pijama limpio!")
		"Estrella":
			unlocked=true
			gift.hide()
			g.say("¡Una estrella de tu tío Alex!  ♥  13")
			g.bouquet+=13
		_:return false
	return true
func treat(k):
	scoop=flavors.find(k)
	cone.get_child(1).material_override=h.paint(["fff4dd","ca8851","945338","fff6dc","88503c","cd9858","ba784a"][scoop])
	cone.show()
	g.mora.pose("Comer",1.7)
	g.get_tree().create_timer(3.,false).timeout.connect(cone.hide)
	g.sound.play("comer")
	food=1.
	g.say("¡"+k+"!")
func tick(dt):
	for pane in panes:
		var rel=g.mora.position-pane[0].global_position
		var near=abs(rel.z)<1.85 and abs(rel.x+pane[1]*1.07)<1.42 and abs(rel.y)<2.
		pane[0].rotation.y=move_toward(pane[0].rotation.y,pane[1]*1.16 if near else 0.,dt*2.4)
	var p=g.mora.position
	var t=g.time
	if shower>0:
		shower-=dt
		for i in foam.size():foam[i].position.y=1.2+fmod(t*.75+i*.23,1.4)
		if shower<=0:
			for n in foam:n.position.y=1.1
			g.mora.position=Vector3(-15.,.055,-6.5)
			g.mora.pose("",0)

	if care:
		energy=energy if g.rest else maxf(.1,energy-dt/660)
		food=maxf(.1,food-dt/840)
		fun=1. if g.mora.state=="Bailar" else maxf(.1,fun-dt/490)
	g.rooms.room=zone(p)
	if g.held!="":g.rooms.prop_room[g.held]=g.rooms.room
	for pair in doors:
		var d=pair[0].global_position.distance_to(p)
		var open=bool(pair[0].get_meta("manual",false)) or d<1.86 or pair[0].global_position.distance_to(g.luma.position)<1.42
		if open!=pair[1].get_meta("opened",false):
			pair[1].set_meta("opened",open)
			if d<2. and not g.sound.fx.playing:g.sound.play("madera")
		pair[1].rotation.y=move_toward(pair[1].rotation.y,-1.53 if open else 0.,dt*5.)
	for n in windows:n[0].rotation.y=move_toward(n[0].rotation.y,n[1]*.88 if g.garden else 0.,dt*2.)
	for i in flowers.size():flowers[i].position.x+=.04*(sin(t*2+i)-sin((t-dt)*2+i))
	for i in breeze.size():
		var n=breeze[i]
		n.position=Vector3(4.+i*3.3+1.35*sin(t*.79+i),1.33+.41*sin(t*2.3+i),5.+.8*cos(t*.53+i))
		n.scale.x=.28+.71*abs(sin(13.*t+i))
	for i in clouds.size():clouds[i].position.x=-35+fmod(t*.19+9*i,84.)
	if t>=next_weather:
		next_weather=t+.18
		var day=clampf(.5+.65*sin((g.hour-6)*PI/12),0,1)
		var color=Color("90d9fb") if not g.rain else Color("a0b5ca")
		sky_mat.sky_top_color=Color("1d1d52").lerp(color,day)
		sky_mat.sky_horizon_color=Color("685688").lerp(Color("ffe7cf"),day)
		h.mood.fog_light_color=sky_mat.sky_horizon_color
		moon.visible=day<.45
		for s in stars:s.visible=moon.visible
		var power=.45 if RenderingServer.get_current_rendering_method()=="gl_compatibility" else 1.
		for l in lamps:l.light_energy=power*(1.25-.8*day) if g.lamp else 0.
		g.sound.weather.volume_db=linear_to_db(maxf(.00001,g.ambient*(.91 if not g.city.indoors(p) else .34)))
	for i in wet.size():
		var n=wet[i]
		n.visible=g.rain or mode==1
		if n.visible:
			n.position=Vector3(p.x+fmod(i*7.71,20)-10,6.-fmod(t*(1.5 if mode else 9.)+i*1.41,6.),maxf(3.6,p.z-5.)+fmod(i*3.797,10.))
			if n.position.z>19. and g.city.indoors(n.position):n.hide()
			n.scale=Vector3(.07,.07,.07) if mode else Vector3(.025,.23,.025)
func outside_house():
	var p=g.mora.position
	return not g.house.upper and (p.z>3.2 or p.z< -12.8 or p.x< -30. or p.x>30.)

func tree_blocks(tree,camera,avatar):
	var center=tree.global_position+Vector3.UP*2.32
	if Geometry3D.get_closest_point_to_segment(center,camera,avatar).distance_squared_to(center)>10.:return false
	if not tree_parts.has(tree):
		tree_parts[tree]=tree.find_children("*","MeshInstance3D",true,false)
	for part in tree_parts[tree]:
		var local_camera=part.to_local(camera)
		for offset in [-.54,0.,.54]:
			var end=part.to_local(avatar+Vector3.UP*offset)
			if part.mesh is SphereMesh:
				if Geometry3D.get_closest_point_to_segment(Vector3.ZERO,local_camera,end).length_squared()<.25:return true
			elif part.get_aabb().intersects_segment(local_camera,end)!=null:return true
	return false

func fade_tree(tree,blocked,dt):
	var alpha=move_toward(opacity.get(tree,1.),.08 if blocked else 1.,dt*4.)
	if alpha==opacity.get(tree,1.):return
	opacity[tree]=alpha
	for part in tree_parts[tree]:
		if not fade_materials.has(part):
			var original=part.material_override
			var ghost=original.duplicate()
			ghost.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
			fade_materials[part]=[original,ghost]
		var pair=fade_materials[part]
		pair[1].albedo_color.a=alpha
		part.material_override=pair[0] if alpha==1. else pair[1]

func cutaway(camera,focus,dt=1.,eyes=false):
	var avatar=g.mora.position+Vector3.UP*.92
	for tree in garden_trees:
		fade_tree(tree,not eyes and not g.free_cam and tree_blocks(tree,camera,avatar),dt)
	if outside_house():
		for group_list in [rear,walls,canopy]:
			for n in group_list:n.show()
		h.wall.show()
		return
	for n in rear:n.visible=camera.z> -12.72 or abs(n.position.x-focus.x)>6.
	for n in walls:n.visible=not ((camera.x-n.position.x)*(focus.x-n.position.x)<0 or abs(focus.x-n.position.x)<.82)
	for n in canopy:n.visible=(focus.z>4.55 and camera.z>4.2) or g.vida.first
	h.wall.visible=camera.z> -12.72 or abs(focus.x)>6.

# Agrupar únicamente partes inmóviles del paisaje. Los interactivos mantienen sus nodos.
func batch():
	var bins={}
	for n in outdoor.find_children("*","MeshInstance3D",true,false):
		if n.get_parent() in garden_trees or n==water or n in flowers or n.material_override.emission_enabled:continue
		var id=n.mesh.get_class()+str(floori(n.global_position.x/14.))+":"+str(floori(n.global_position.z/14.))
		if not bins.has(id):bins[id]=[]
		bins[id].append(n)
	for nodes in bins.values():
		if nodes.size()<5:continue
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.mesh=nodes[0].mesh
		mm.instance_count=nodes.size()
		var m=MultiMeshInstance3D.new()
		m.multimesh=mm
		var mat=StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo=true
		mat.roughness=.78
		m.material_override=mat
		outdoor.add_child(m)
		for i in nodes.size():
			var node=nodes[i]
			mm.set_instance_transform(i,node.global_transform)
			mm.set_instance_color(i,node.material_override.albedo_color.srgb_to_linear())
			node.free()
