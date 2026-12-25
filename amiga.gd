extends Node3D
var body
var head
var eyes
var cat
var room
var base
var limbs=[]
var path=PackedVector3Array()
var speed=2.1
var phase=0.
var blink=2.1
var state=""
var timer=0.
var step=0.
var gait=0.
var hat
var skirt
var cloth
var joy=0.
var graph=AStarGrid2D.new()

func setup(home,is_cat,p):
	room=home
	cat=is_cat
	position=p
	var model=room.original("luma" if cat else "mora")
	model.reparent(self,false)
	model.transform=Transform3D.IDENTITY
	body=model.get_node("Cadera")
	base=body.position
	head=body.get_node("Cabeza")
	eyes=head.get_node("Ojos")
	for k in ["Brazo","Brazo2","Pierna","Pierna2"]:
		limbs.append(body.get_node(k))
	if cat:
		scale=Vector3.ONE*1.39
		hat=room.pod(body,0,.085,-.27,.07,.32,.077,"e99658")
		room.pod(body,0,.06,.13,.4,.064,.32,"66bdbe")
		room.pod(body,0,.012,.235,.062,.062,.062,"ffcb59")
	else:
		hat=Node3D.new()
		head.add_child(hat)
		for s in [-1,1]:
			room.pod(hat,-.25+s*.09,.34,.31,.22,.154,.083,"e44672").rotation.z=s*.4
		room.pod(hat,-.25,.34,.36,.105,.105,.065,"ffd875")
		skirt=room.pod(body,0,.006,0,.627,.255,.485,"dd6390")
		cloth=body.get_node("Torso")
	graph.region=Rect2i(-24,-16,49,33)
	graph.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	graph.update()
	rebuild()

func rebuild():
	for x in range(-24,25):
		for z in range(-16,17):
			graph.set_point_solid(Vector2i(x,z),not room.allowed(Vector3(x*.2,0,z*.2),null,.21 if cat else .28))

func near(p):
	var best=Vector2i.ZERO
	var dist=INF
	for x in range(-23,24):
		for z in range(-15,16):
			var d=(p.x-x*.2)**2+(p.z-z*.2)**2
			if d<dist and not graph.is_point_solid(Vector2i(x,z)):
				best=Vector2i(x,z)
				dist=d
	return best

func go(p,fast=false):
	state=""
	timer=0
	speed=3.65 if fast else (1.44 if cat else 2.12)
	path.clear()
	var ids=graph.get_id_path(near(position),near(p))
	for i in ids:path.append(Vector3(i.x*.2,.055,i.y*.2))

func pose(s,duration):
	state=s
	timer=duration
	path.clear()

func dress(index,bow):
	var tint=["ffffff","88fff8","cba1ff","ffda70","86baff"][index]
	hat.visible=bow
	skirt.visible=index!=0
	skirt.material_override=room.paint(tint)
	cloth.material_override=room.paint(["ffeaff","69cfbd","ad8be4","f7bc54","699ee6"][index]) if index else limbs[0].material_override

func tick(dt,t,held):
	if state=="Dormir" or state=="Sentarse":timer=999999
	timer=maxf(0,timer-dt)
	if timer<=0:state=""
	var moving=not path.is_empty()
	if moving:
		var target=path[0]
		var v=target-position
		if v.length_squared()>.00001: rotation.y=lerp_angle(rotation.y,atan2(v.x,v.z),minf(1,dt*15))
		position=position.move_toward(target,speed*dt)
		if position.distance_to(target)<.001:path.remove_at(0)
		phase+=dt*speed*(10 if cat else 6)
	var sleep=state=="Dormir"
	var dance=state=="Bailar"
	var sit=state=="Sentarse"
	if dance:phase+=dt*10
	gait=move_toward(gait,1 if moving or dance else 0,dt*9)
	blink-=dt
	if blink<0:blink=randf_range(2,5)
	eyes.scale.y=.07 if sleep or state=="Mimos" or blink<.12 else 1.
	head.rotation.z=.055*sin(t*2)+(.22*sin(phase*.5) if dance else .0)
	head.rotation.x=.34 if state=="Comer" else .035*sin(t*3)
	var wave=sin(phase)*gait
	body.position=base+Vector3(0,.012*sin(t*3)+abs(wave)*.055,0)
	body.rotation.z=wave*(.26 if dance else .047)
	body.rotation.x=0
	if sleep and not cat:
		body.rotation.x=-PI/2
		body.position=Vector3(0,.32,0)
	if sit:body.position.y-=.23
	if state=="Saltar":body.position.y+=.62*sin(PI*timer/.64)
	if state=="Mimos":body.position.y+=.11*abs(sin(timer*7))
	for i in 4:
		var a=wave*(.67 if i in [0,3] else -.67)
		if i<2 and held:a=-1.17
		if i>=2 and sit:a=-1.46
		limbs[i].rotation.x=a
		limbs[i].rotation.z=(1.83+.32*wave if dance and i<2 else 0.)*(-1 if i==0 else 1)
	if cat:head.get_node("Orejas").rotation.z=.11*sin(t*3.2);hat.rotation.z=.62*sin(t*(7 if state=="Mimos" else 2))
