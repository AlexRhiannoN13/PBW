extends RefCounted
# Taller creativo: lo que Mora hace queda en el estante y sirve para regalar.
const OBRAS={"Jarrón":"ff9fbe","Collar":"ffd257","Robot":"6fd0ff","Barrilete":"8fd86f"}
const LUGAR={"Torno":Vector3(-28.8,0,-4.1),"Mesa de arte":Vector3(-26.7,0,-4.1),"Obras":Vector3(-20.6,0,-4.45),"Atril":Vector3(-28.7,0,1.6)}
var g
var made=[]
var shown
var wheel
var pot
func setup(game):
	g=game
	var h=g.home
	var o=g.house
	var c=g.city
	var n=h.group("Torno",LUGAR.Torno,1.1,1.)
	c.sections.Torno=LUGAR.Torno+Vector3(0,.055,1.1)
	for s in [-1,1]:
		for t in [-1,1]:o.b(n,s*.42,.4,t*.36,.12,.8,.12,"8a4f36")
	o.b(n,0,.78,0,1.1,.12,1.,"c98354")
	wheel=o.node(n,0,.88,0)
	g.musica.drum(wheel,0,0,0,.74,.07,"c7cfdf")
	pot=o.node(wheel,0,.05,0)
	vase(pot,"d99a6c")
	n=h.group("Mesa de arte",LUGAR["Mesa de arte"],2.1,1.)
	c.sections["Mesa de arte"]=LUGAR["Mesa de arte"]+Vector3(0,.055,1.1)
	o.table_legs(n,.9,.36,.8,"8a4f36")
	o.b(n,0,.84,0,2.1,.12,1.,"ffe0b1")
	for i in 5:
		var jar=o.node(n,-.8+i*.2,.9,-.28)
		g.musica.drum(jar,0,.09,0,.15,.18,o.accent[i])
		o.b(jar,.02,.3,0,.03,.3,.03,"fff6de").rotation.z=.2
	o.b(n,.35,.915,.05,.7,.02,.5,"fffaf0")
	for i in 3:o.b(n,.2+i*.16,.93,.05,.1,.02,.3,o.accent[i]).rotation.y=i*.4
	n=h.group("Obras",LUGAR.Obras,3.,.55)
	c.sections.Obras=LUGAR.Obras+Vector3(0,.055,.95)
	for y in [.12,.86,1.6]:o.b(n,0,y,0,3.,.1,.5,"ffd98c")
	for s in [-1,0,1]:o.b(n,s*1.46,.9,0,.1,1.7,.5,"ff9d6b")
	shown=o.node(n,0,0,0)
	n=h.group("Atril",LUGAR.Atril,1.3,.8)
	c.sections.Atril=LUGAR.Atril+Vector3(0,.055,-1.)
	n.rotation.y=PI
	for s in [-1,1]:o.b(n,s*.4,.9,0,.1,1.9,.1,"c37852").rotation.z=s*.16
	o.b(n,0,1.3,.1,1.4,1.,.08,"fff4cf")
	g.studio.face(n,1.26,.8,Vector3(0,1.3,.15))
	refresh()

func vase(n,c):
	var o=g.house
	for part in [[.0,.26],[.09,.36],[.19,.4],[.29,.3],[.37,.2],[.43,.26]]:o.e(n,0,part[0]+.05,0,part[1],.15,part[1],c)

func model(n,k,tint):
	var o=g.house
	match k:
		"Jarrón":
			vase(n,tint)
			for i in 5:o.e(n,.19*cos(i*1.26),.24,.19*sin(i*1.26),.07,.07,.07,"fff6de")
		"Collar":
			for i in 12:o.e(n,.2*cos(i*TAU/12.),.24+.17*sin(i*TAU/12.),0,.1,.1,.1,[tint,"fff6de","ff8fb7"][i%3])
		"Robot":
			o.b(n,0,.2,0,.3,.26,.22,tint)
			o.b(n,0,.43,0,.24,.18,.2,"fff6de")
			for s in [-1,1]:
				o.e(n,s*.06,.44,.1,.06,.06,.04,"3a2433")
				o.e(n,s*.2,.22,0,.09,.2,.1,"ffd257")
				o.e(n,s*.09,.05,0,.12,.12,.16,"5a3168")
			o.e(n,0,.58,0,.07,.07,.07,"ff6f86")
		"Barrilete":
			var kite=o.b(n,0,.3,0,.34,.34,.03,tint)
			kite.rotation.z=PI/4
			o.b(n,0,.3,.02,.03,.46,.02,"fff6de")
			for i in 3:o.e(n,.03*sin(i*2.),.04-.05*i,.02,.1,.05,.03,["ff8fb7","ffd257","8fd3b6"][i])

func refresh():
	for n in shown.get_children():n.free()
	var last=made.slice(-8)
	for i in last.size():
		var n=g.house.node(shown,-1.08+.72*(i%4),.92 if i<4 else .18,.02)
		model(n,last[i][0],g.look.colors[last[i][1]])
	pot.visible=false

func use(k):
	match k:
		"Torno":craft("Jarrón")
		"Mesa de arte":
			g.vida.panel("¿Qué hacemos?")
			var r=g.vida.row(1)
			for item in ["Collar","Robot","Barrilete"]:g.vida.card(r,item,func():g.vida.close();craft(item))
			g.vida.btn(g.vida.row(3),"Cerrar",g.vida.close)
		"Obras":gallery()
		"Atril":g.draw_panel()
		_:return false
	return true

func craft(k):
	g.mora.rotation.y=PI
	g.chef.play(k,func():
		made.append([k,randi()%7])
		if made.size()>24:made.pop_front()
		refresh()
		g.world.fun=1.
		g.save()
		g.say("¡Al estante!"),Callable(),func():pot.hide())

func count(k):return made.filter(func(m):return m[0]==k).size()
# Entrega una obra, por ejemplo para regalársela a alguien del barrio.
func take(k):
	for i in range(made.size()-1,-1,-1):
		if made[i][0]==k:
			made.remove_at(i)
			refresh()
			return true
	return false

func gallery():
	g.vida.panel("Mis obras")
	var r=g.vida.row(1)
	for k in OBRAS:
		var b=g.vida.card(r,k,func():g.vida.close();go_make(k))
		var total=Label.new()
		var tile=r.get_child(-1)
		tile.add_child(total)
		total.text=str(count(k))
		total.position=Vector2(8,4)
		total.size=Vector2(40,40)
		total.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		total.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		total.add_theme_font_size_override("font_size",24)
		total.add_theme_stylebox_override("normal",g.face.pill("ff8fa8"))
	g.vida.btn(g.vida.row(3),"Cerrar",g.vida.close)
func go_make(k):
	var place="Torno" if k=="Jarrón" else "Mesa de arte"
	g.tapped(place,Vector2.ZERO)

func tick(dt):
	var busy=g.chef.doing("Jarrón")
	if busy:
		pot.show()
		wheel.rotate_y(dt*5.)
		pot.scale=Vector3.ONE*lerpf(.4,1.,clampf((g.chef.task.i+g.chef.progress)/2.,0.,1.))
	elif pot.visible:pot.hide()

func save():return made
func restore(d):
	made.clear()
	if d is Array:
		for m in d.slice(-24):
			if m is Array and m.size()==2 and m[0] in OBRAS and (m[1] is float or m[1] is int) and is_finite(m[1]):made.append([m[0],clampi(int(m[1]),0,6)])
	refresh()
