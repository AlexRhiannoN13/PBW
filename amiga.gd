extends Node3D
const Bounds=preload("res://limites.gd")
const Modelo=preload("res://mora.gd")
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
var cloth
var joy=0.
var graph=AStarGrid2D.new()

func setup(home,is_cat,p):
	room=home
	cat=is_cat
	position=p
	if cat:
		var model=room.original("luma")
		model.reparent(self,false)
		model.transform=Transform3D.IDENTITY
		body=model.get_node("Cadera")
	else:body=Modelo.crear(self)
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
		head.get_node("Gorro").add_child(hat)
		for s in [-1,1]:
			room.pod(hat,-.25+s*.09,.34,.31,.22,.154,.083,"e44672").rotation.z=s*.4
		room.pod(hat,-.25,.34,.36,.105,.105,.065,"ffd875")
		cloth=body.get_node("Torso")
	graph.region=Bounds.GRID
	graph.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	graph.update()
	if get_parent()==home.get_parent():rebuild()

var boost=1.
var stick=Vector2.ZERO
var velocity=Vector2.ZERO
var sprint=0.
func rebuild():
	graph.fill_solid_region(graph.region,false)
	var margin=.21 if cat else .28
	for pair in room.blocks:
		var p=pair[0].global_position
		var mid=Vector2(p.x,p.z)*5
		var half=(pair[1]*.5+Vector2.ONE*(margin+.001))*5
		var a=Vector2i((mid-half).ceil())
		var b=Vector2i((mid+half).floor())
		var rect=Rect2i(a,b-a+Vector2i.ONE).intersection(graph.region)
		if rect.has_area():graph.fill_solid_region(rect,true)
	var r=graph.region
	graph.fill_solid_region(Rect2i(-312,-64,152,131),true)
	for rect in [Rect2i(r.position,Vector2i(r.size.x,2)),Rect2i(r.end-Vector2i(r.size.x,4),Vector2i(r.size.x,4)),Rect2i(r.position,Vector2i(2,r.size.y)),Rect2i(r.end-Vector2i(2,r.size.y),Vector2i(2,r.size.y))]:graph.fill_solid_region(rect,true)
func near(p):
	var c=Vector2i(roundi(p.x*5),roundi(p.z*5)).clamp(graph.region.position+Vector2i(2,2),graph.region.end-Vector2i(3,5))
	for r in 25:
		var best=INF
		var out=c
		for x in range(-r,r+1):
			for z in range(-r,r+1):
				if maxi(abs(x),abs(z))!=r:continue
				var q=c+Vector2i(x,z)
				if graph.is_in_boundsv(q) and not graph.is_point_solid(q) and x*x+z*z<best:
					best=x*x+z*z
					out=q
		if best<INF:return out
	return Vector2i.ZERO

func go(p,fast=false):
	velocity=Vector2.ZERO
	state=""
	timer=0
	speed=3.65 if fast else (1.44 if cat else 2.12)
	path.clear()
	var ids=graph.get_id_path(near(position),near(p))
	for i in ids:path.append(Vector3(i.x*.2,.055,i.y*.2))
	return not path.is_empty()

func gate_allows(candidate):
	var game=get_parent()
	if not game.get("house"):return true
	return game.house.entrance.request_passage(candidate,.21 if cat else .28)

func can_step(candidate):
	var game=get_parent()
	if not cat and game.get("house") and game.house.upper:
		var nav=game.house.graph
		var cell=Vector2i(roundi(candidate.x*5),roundi(candidate.z*5))
		return nav.is_in_boundsv(cell) and not nav.is_point_solid(cell)
	return room.allowed(candidate,null,.21 if cat else .28)

# Último paso del cuadro: la pose terminada pasa al esqueleto.
func acomodar(dt,animo=1.):
	if cat:return
	var mood=state
	var game=get_parent()
	if game and game.get("rueda") and game.rueda.saludo>0.:mood="Saludo"
	elif gesture in [1,3]:mood="Saludo"
	elif gesture==0:mood="Mirar"
	Modelo.titere(body).acomodar(dt,mood,gait,animo)
func pose(s,duration):
	state=s
	timer=duration
	path.clear()

func dress(index,bow):
	var tint=["ffffff","88fff8","cba1ff","ffda70","86baff"][index]
	hat.visible=bow
	Modelo.ropa(body,index,tint)

# Cuando Mora espera, mira alrededor, saluda, se estira o da un saltito.
var gesture=-1
var gesture_time=0.
var rest_time=4.
func live(dt,t,occupied):
	var game=get_parent()
	if not cat and game and game.get("rueda") and game.rueda.saludo>0.:
		# Presentación de la rueda: brazos abiertos y un saludo.
		var u=game.rueda.saludo
		for i in 2:
			limbs[i].rotation.z=(1 if i else -1)*lerpf(0.,1.05+(.55*maxf(0.,sin(t*1.3))*(1.+.35*sin(t*9.)) if i else 0.),u)
			limbs[i].rotation.x=-.42*u
		head.rotation.z=.09*sin(t*1.6)
		head.rotation.x=-.05
		gesture=-1
		return
	var chef=game.get("chef") if game else null
	if chef!=null and chef.active() and not chef.low():
		# Mientras se cocina o se limpia, las manos trabajan.
		gesture=-1
		for i in 2:limbs[i].rotation.x=lerpf(limbs[i].rotation.x,-1.15+.28*sin(t*7.+i*PI),1.-exp(-dt*12.))
		head.rotation.x=.16
		return
	if occupied or not path.is_empty() or (game and (game.get("rest") or (game.get("house") and game.house.activity!=""))):
		gesture=-1
		rest_time=3.5
		return
	if gesture<0:
		rest_time-=dt
		if rest_time<=0.:
			gesture=randi()%4
			gesture_time=0.
		return
	gesture_time+=dt
	var u=clampf(gesture_time/2.2,0.,1.)
	var k=smoothstep(0.,.18,u)*(1.-smoothstep(.8,1.,u))
	match gesture:
		0:
			head.rotation.y+=.62*sin(u*TAU)*k
			body.rotation.y+=.14*sin(u*TAU)*k
		1:
			limbs[1].rotation.z=(2.5+.34*sin(t*11.))*k
			head.rotation.z+=.13*k
		2:
			for i in 2:limbs[i].rotation.z=(1 if i else -1)*2.75*k
			body.position.y+=.05*k
			head.rotation.x-=.2*k
		3:
			body.position.y+=.13*absf(sin(u*TAU))*k
			for i in 2:limbs[i].rotation.z=(1 if i else -1)*.7*absf(sin(u*TAU))*k
	if u>=1.:
		gesture=-1
		rest_time=randf_range(4.,9.)

func tick(dt,t,held):
	if state=="Dormir" or state=="Sentarse":timer=999999
	timer=maxf(0,timer-dt)
	if timer<=0:state=""
	var moving=not path.is_empty()
	if stick.length_squared()>.001 or velocity.length_squared()>.001:
		velocity=velocity.move_toward(stick*4.2*boost,dt*19.)
		speed=velocity.length()
		moving=speed>.07
		var before=position
		var steps=maxi(1,ceili(speed*dt/.09))
		for i in steps:
			for step_axis in [Vector3(velocity.x,0,0),Vector3(0,0,velocity.y)]:
				var candidate=position+step_axis*dt/steps
				if not cat and get_parent().get("house") and get_parent().house.walk_stairs(candidate):continue
				if can_step(candidate) and gate_allows(candidate):position=candidate
		if moving:rotation.y=lerp_angle(rotation.y,atan2(velocity.x,velocity.y),minf(1,dt*13.))
		var travel=before.distance_to(position)
		phase+=travel*lerpf(6.8,4.4,sprint)
		moving=travel>.0001
	elif moving:
		pass
	sprint=move_toward(sprint,clampf((speed-2.)*.48,0,1) if moving else 0.,dt*6.)
	if not path.is_empty():
		var target=path[0]
		var v=target-position
		if v.length_squared()>.00001: rotation.y=lerp_angle(rotation.y,atan2(v.x,v.z),minf(1,dt*15))
		var candidate=position.move_toward(target,speed*dt)
		var stairs=not cat and get_parent().get("house") and get_parent().house.climbing
		if not stairs and not gate_allows(candidate):return
		if stairs or can_step(candidate) or not can_step(position):
			position=candidate
		else:
			path.clear()
			if not cat and get_parent().get("house"):get_parent().busy=""
			return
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
	body.rotation.x=.18*sprint
	body.rotation.y=.12*wave
	if not cat:
		hat.rotation.z=sin(phase*2.)*.09*gait
		head.rotation.y=-wave*.095
		body.position.y+=.06*sprint*abs(wave)
	if sleep and not cat:
		body.rotation.x=-PI/2
		body.position=Vector3(0,.32+.013*sin(t*3),0)
	if sit:body.position.y-=.23 if cat else .23+Modelo.ALTO
	if state=="Saltar":body.position.y+=.62*sin(PI*timer/.64)
	if state=="Mimos":body.position.y+=.11*abs(sin(timer*7))
	for i in 4:
		var a=wave*(1.+.53*sprint)*(.67 if i in [0,3] else -.67)
		if i>=2 and not cat:a+=maxf(0,cos(phase)*(1 if i==2 else -1))*.44*sprint
		if i<2 and held:a=-1.17
		if i>=2 and sit:a=-1.46
		# Los brazos y las piernas pasan de una pose a otra sin saltos.
		var ease=1.-exp(-dt*(26. if moving else 13.))
		var side=(1.83+.32*wave if dance and i<2 else 0.)*(-1 if i==0 else 1)
		limbs[i].rotation.x=lerpf(limbs[i].rotation.x,a,ease)
		limbs[i].rotation.z=lerpf(limbs[i].rotation.z,side,ease)
	if not cat:live(dt,t,moving or held or state!="")
	if cat:head.get_node("Orejas").rotation.z=.11*sin(t*3.2);hat.rotation.z=.62*sin(t*(7 if state=="Mimos" else 2))
