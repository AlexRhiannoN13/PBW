extends RefCounted
# Terraza sobre el lavadero: biblioteca al aire libre, telescopio, hamaca y macetas.
# El piso y las barandas se arman dos veces: una para estar arriba y otra para verla desde el barrio.
const OESTE=-30.
const ESTE=-18.
var g
var hammock
var lanterns=[]
func build(game):
	g=game
	var o=g.house
	for child in g.world.canopy[4].get_children():
		if child.position.y>4.:child.hide()
	deck(o.loft)
	var n=o.station("Biblioteca",-24.,-12.05,5.2,.8,2.9)
	for s in [-1,0,1]:
		o.b(n,s*1.75,1.2,-.1,1.7,2.4,.12,"8a4f36")
		for y in [.12,.7,1.28,1.86,2.4]:o.b(n,s*1.75,y,.1,1.7,.09,.5,"c98354")
		for e in [-1,1]:o.b(n,s*1.75+e*.82,1.2,.1,.08,2.4,.5,"c98354")
		for row in 4:
			for i in 8:
				if (i+row*3+s)%7==0:continue
				var high=.32+.1*absf(sin(i*3.+row))
				o.b(n,s*1.75-.65+i*.18,.17+row*.58+high*.5,.12,.13,high,.32,o.accent[(i+row*2+s+5)%5])
	o.bear(n,Vector3(-1.95,2.45,.1),.6)
	for s in [-1,1]:
		o.e(n,s*1.05,.17,1.5,1.3,.36,1.2,["ff9fbe","8fd3c4"][int(s>0)])
		o.e(n,s*1.05,.5,1.04,1.2,.62,.45,["ffb9cf","a9e4d6"][int(s>0)])
	o.e(n,0,.02,1.7,4.6,.04,2.6,"fff0c4")
	o.solids.append(Rect2(-26.,-11.3,4.,1.5))
	n=o.station("Telescopio",-28.3,-7.2,.9,.9,1.05)
	for i in 3:
		var leg=o.b(n,.24*cos(i*TAU/3.),.5,.24*sin(i*TAU/3.),.08,1.05,.08,"8a4f36")
		leg.rotation=Vector3(sin(i*TAU/3.)*.32,0,-cos(i*TAU/3.)*.32)
	var tube=o.node(n,0,1.12,0)
	tube.rotation.x=.6
	o.b(tube,0,0,-.1,.26,.26,1.2,"7a5cd0")
	o.b(tube,0,0,-.72,.34,.34,.16,"ffd257")
	o.b(tube,0,0,.55,.18,.18,.2,"ffd257")
	n=o.station("Hamaca paraguaya",-28.3,-1.6,1.2,2.9,0.)
	o.goals["Hamaca paraguaya"]=Vector3(-27.1,o.Y+.055,-1.6)
	for s in [-1,1]:
		o.b(n,0,.75,s*1.4,.14,1.5,.14,"8a4f36")
		o.b(n,0,.06,s*1.3,.9,.12,.2,"8a4f36")
	hammock=o.node(n,0,1.4,0)
	for i in 15:
		var u=(i-7)/7.
		o.b(hammock,0,-.86+.8*u*u,u*1.25,.86,.06,.2+.12*absf(u),o.accent[floori(i/3.)]).rotation.x=-atan(1.28*u)
	n=o.station("Macetas",-20.6,-11.9,2.4,.8,1.15)
	o.b(n,0,.5,0,2.3,.1,.7,"c98354")
	for s in [-1,1]:o.b(n,s*1.,.25,0,.12,.5,.6,"8a4f36")
	for i in 4:
		o.e(n,-.8+i*.54,.7,0,.36,.36,.36,o.accent[i])
		for j in 4:o.e(n,-.8+i*.54+.1*cos(j*1.6),1.+.05*j,.1*sin(j*1.6),.2,.2,.2,["6fbf72","8fd07a",o.accent[(i+1)%5]][j%3])
	for i in 9:
		var bulb=o.e(o.loft,-29.+i*1.3,2.6-.28*sin(PI*fmod(i,4.)/4.),1.9,.2,.24,.2,"ffe9a8")
		lanterns.append(bulb)
	for x in [-29.4,-24.,-18.6]:o.b(o.loft,x,1.35,1.9,.1,2.7,.1,"8a4f36")
	o.b(o.loft,-24.,2.7,1.9,10.9,.05,.05,"8a4f36")
	# Copia liviana para la vista desde afuera.
	var outside=o.node(g.world.canopy[4],0,0,0)
	outside.global_position=Vector3(0,o.Y,0)
	deck(outside)
	for k in ["Biblioteca","Telescopio","Hamaca paraguaya","Macetas"]:
		var copy=o.stations[k].duplicate()
		outside.add_child(copy)

func deck(parent):
	var o=g.house
	for i in 40:o.b(parent,-24.,-.09,-12.6+i*.4,12.,.18,.38,["e9b987","dba673","f0c597"][i%3])
	o.b(parent,-24.,-.24,-4.8,12.1,.14,16.1,"fff4dc")
	for edge in [[-24.,-12.75,12.,true],[-24.,3.15,12.,true],[-29.93,-4.8,15.9,false]]:
		var wide=edge[3]
		o.b(parent,edge[0],1.,edge[1],edge[2] if wide else .16,.12,.16 if wide else edge[2],"fff6de")
		o.b(parent,edge[0],.14,edge[1],edge[2] if wide else .14,.1,.14 if wide else edge[2],"fff6de")
		var posts=int(edge[2]/.6)
		for i in posts+1:
			var off=(float(i)/posts-.5)*edge[2]
			o.b(parent,edge[0]+(off if wide else 0.),.55,edge[1]+(0. if wide else off),.09,.9,.09,["ffb9c8","9fd9cf","ffe1a0"][i%3])

func use(k):
	var o=g.house
	if k=="Macetas":
		g.chef.play("Regar",func():g.world.fun=1.;g.say("¡Qué lindas!"))
		return true
	if k=="Hamaca paraguaya":
		o.last_room=o.goals[k]
		o.activity=k
		o.clock=0.
		g.mora.pose("Sentarse",99.)
		g.look_at_mora(7.)
		g.yaw=.8
		return true
	return false

func tick(_dt):
	var o=g.house
	var on=o.activity=="Hamaca paraguaya"
	hammock.rotation.z=.22*sin(g.time*1.6) if on else move_toward(hammock.rotation.z,0.,.01)
	if on:
		var m=g.mora
		m.global_position=hammock.to_global(Vector3(0,-.75,.25))
		m.rotation=Vector3(0,PI*.5,0)
		m.body.rotation.z=hammock.rotation.z
		g.world.energy=minf(1.,g.world.energy+.0008)
		if o.clock>14.:
			m.body.rotation.z=0.
			o.end_action()
			g.say("¡Qué descanso!")
	if o.upper:
		var glow=g.lamp or g.hour<7 or g.hour>18
		for i in lanterns.size():lanterns[i].material_override=g.home.paint("fff3b0" if glow else o.accent[i%5])
