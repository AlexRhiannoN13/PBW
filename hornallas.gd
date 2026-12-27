extends RefCounted
var g
var oven
var fires=[]
var clouds=[]
var knobs=[]
var pan
var hood
var fan
var light
var bubbles=[]
func center(i):
	return Vector3(.31*(1 if i%2 else -1),1.32,.24*(1 if i>1 else -1))
func setup(game):
	g=game
	oven=g.home.items.Horno
	var c=g.city
	for i in 4:
		var fire=c.node(oven,0,0,0)
		fire.position=center(i)
		fires.append(fire)
		knobs.append(c.b(oven,-.45+.3*i,1.19,.611,.018,.068,.014,"614871"))
		for j in 8:
			var angle=TAU*j/8
			c.e(fire,.145*cos(angle),.056,.145*sin(angle),.05,.12,.05,"51cffc" if j%2 else "ffc361")
	pan=c.node(oven,0,0,0)
	c.e(pan,0,0,0,.83,.08,.78,"35405b")
	g.house.hoop(pan,Vector3(0,.046,0),.396,.044,"546078")
	c.b(pan,-.55,.04,0,.39,.07,.1,"914835")
	c.b(pan,-.72,.04,0,.05,.08,.11,"f3ae56")
	hood=c.node(oven,0,2.78,-.04)
	c.b(hood,0,.44,-.32,.67,.88,.39,"8aa3b7")
	c.b(hood,0,.14,0,1.18,.24,.78,"9cb8c8")
	c.b(hood,0,0,0,1.47,.15,1.05,"476178")
	light=c.b(hood,.45,0,.53,.23,.061,.03,"ffbe58")
	fan=c.node(hood,0,-.087,0)
	for i in 3:c.b(fan,0,0,0,.64,.018,.081,"cadae4").rotation.y=PI*i/3
	for i in 12:clouds.append(c.e(oven,0,0,0,.1,.1,.1,"fff3da"))
	for i in 9:bubbles.append(c.e(g.house.pot,.29*cos(i*2.4),.24,.27*sin(i*2.4),.04,.04,.04,"fffef2"))
func panel():
	var v=g.vida
	var d=v.afternoon.d
	v.panel("Hornallas")
	for j in 2:
		var row=v.row(j)
		for i in range(2*j,2*j+2):
			var on=d.fires[i]
			var b=v.btn(row,"Encendida" if on else "Apagada",toggle.bind(i),"ffc48f" if on else "d8def2")
			b.icon=g.signs.get_icon("Fuego" if on else "Hornalla")
			g.face.tile(b,Vector2(210,92),54,18)
	var row=v.row(2)
	var air=v.btn(row,"Campana",toggle.bind(4),"a9ecc9" if d.hood else "d8def2")
	air.icon=g.signs.get_icon("Campana")
	g.face.tile(air,Vector2(180,92),50,18)
	g.face.tile(v.btn(row,"Apagar",toggle.bind(5)),Vector2(180,92),50,18)
	if d.recipe=="Pizza de Mora" and d.stage==14:
		var heat=v.btn(row,"Encender horno" if d.oven_off else "Apagar horno",toggle.bind(6))
		heat.icon=g.signs.get_icon("Cocina")
		g.face.tile(heat,Vector2(200,92),50,18)
	if d.recipe!="" and d.wait<=0:v.btn(v.row(3),"Cocinar",g.house.prepare,"ffcf7f")
	else:v.btn(v.row(3),"Recetario",v.afternoon.book)
	v.btn(v.row(4),"Cerrar",v.close)
func toggle(i):
	var d=g.vida.afternoon.d
	if i==4:d.hood=not d.hood
	elif i==6 and d.recipe=="Pizza de Mora" and d.stage==14:d.oven_off=not d.oven_off
	elif i==5:
		d.fires.fill(false)
	else:d.fires[i]=not d.fires[i]
	g.sound.play("clic")
	g.save()
	panel()
func burner(d):
	if d.recipe=="Hamburguesa" and d.stage in [3,4,5]:return 3
	if d.recipe=="Fideos" and d.stage in [5,6,7,8]:return 2
	return -1
func paused(d):
	var i=burner(d)
	return i>=0 and not d.fires[i] and (d.wait>0 or (d.recipe=="Fideos" and d.stage<8) or (d.recipe=="Hamburguesa" and d.stage<5))
func tick(dt,d):
	var t=g.time
	var distance=g.mora.position.distance_to(oven.global_position)
	for i in 4:
		fires[i].visible=d.fires[i]
		knobs[i].rotation.z=-1.32 if d.fires[i] else 0.
		if d.fires[i]:fires[i].scale.y=.88+.18*sin(t*18+i)
	fan.visible=d.hood
	if d.hood:fan.rotate_y(dt*17)
	light.material_override=g.home.paint("87ffcf" if d.hood else "ffbe58")
	g.sound.motor("campana",d.hood,distance)
	g.sound.motor("hornalla",true in d.fires,distance)
	var i=burner(d)
	var hot=i>=0 and d.fires[i]
	pan.visible=d.recipe=="Hamburguesa" and d.stage in [2,3,4,5]
	pan.position=center(3)+Vector3.UP*.12
	var boiling=hot and i==2 and (d.stage>5 or d.wait<3)
	for j in bubbles.size():
		var bubble=bubbles[j]
		bubble.visible=boiling
		if boiling:
			var pulse=fposmod(t*2.1+j*.31,1.)
			bubble.position.y=.24+.11*pulse
			bubble.scale=Vector3.ONE*(.023+.052*sin(PI*pulse))
	for j in clouds.size():
		var cloud=clouds[j]
		cloud.visible=(boiling or (hot and i==3)) and (not d.hood or j<4)
		if not cloud.visible:continue
		var rise=fposmod(t*(1.4 if d.hood else .68)+j*.17,1.)
		cloud.position=center(i)+Vector3(.22*sin(j+rise),.42+rise*.91,.19*cos(j+rise))
		if d.hood:cloud.position=cloud.position.lerp(Vector3(0,2.68,0),rise)
		cloud.scale=Vector3.ONE*maxf(.001,sin(PI*rise)*(.084 if d.hood else .145))
		cloud.material_override=g.home.paint("ffeedd" if boiling else "c6b1a8")
