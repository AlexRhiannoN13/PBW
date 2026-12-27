extends RefCounted
var g
var h
var room="Dormitorio"
var roots={}
var common={}
var obstacles={}
var bedroom=[]
var fridge
var tv
var screen
var backlight
var open=false
var channel=0
var stage=0
var food=0
var pear
var dish
var lamp
var prop_room={"Pelota":"Dormitorio","Osito":"Dormitorio","Pera":"Dormitorio"}
var key_room={}
var recipes=["Pera","Licuado","Helado"]
var spots={}
var water
var flow=0.
var box
var night
var stove
var fridge_anim
var buttons=[]
var memory=[]
var first=-1
var lock=false

func add(k,p,size=Vector2.ZERO):
	var n=h.group(k,p)
	n.reparent(roots[room],false)
	key_room[k]=room
	if size!=Vector2.ZERO:obstacles[room].append([n,size])
	return n

func init(game):
	g=game
	h=g.home
	obstacles[room]=h.blocks.duplicate()
	for n in h.get_children():
		if n in [h.sun,h.bulb,h.wall] or n is WorldEnvironment or n in [h.items.Osito,h.items.Pera,h.items.Pelota]:continue
		if n is MeshInstance3D and n.position.y<0:continue
		bedroom.append(n)
	for k in h.items:
		if k not in ["Osito","Pera","Pelota","Ventana"]:key_room[k]=room
	for r in ["Cocina","Living"]:
		room=r
		roots[r]=Node3D.new()
		h.add_child(roots[r])
		obstacles[r]=[]
		var root=roots[r]
		var rug_z=-2. if r=="Cocina" else .66
		var rug_x=1.42 if r=="Cocina" else 1.
		h.pod(root,0,.017,rug_z,4.22*rug_x,.06,2.73*rug_x,"9fd6c9" if r=="Cocina" else "c3a9e8")
		h.pod(root,0,.034,rug_z,3.93*rug_x,.044,2.45*rug_x,"fbe6c7")
		for s in [-1,1]:
			if r=="Cocina" and s==-1:continue
			var planter=Node3D.new()
			root.add_child(planter)
			planter.position=Vector3(s*5.21,0,-5.25)
			obstacles[r].append([planter,Vector2(.72,.72)])
			h.pod(planter,0,.34,0,.6,.73,.56,"e89a84")
			for i in 6:
				h.pod(planter,.18*cos(i),.96,.18*sin(i),.27,.96,.27,"65b69f").rotation.z=cos(i)*.52
		if r=="Cocina":kitchen()
		else:living()
	room="Dormitorio"
	pear=h.items.Pera
	dish=Node3D.new()
	pear.add_child(dish)
	h.pod(dish,0,0,0,.56,.085,.49,"fff2d4")
	h.pod(dish,0,.03,0,.5,.05,.43,"a5e5ed")
	switch_to(room,true)

func kitchen():
	var n=add("Heladera",Vector3(-5.06,0,-2.16),Vector2(1.51,1.38))
	h.box(n,0,1.36,-.29,1.51,2.72,.68,"77bfb7")
	for side in [-1,1]:h.box(n,.7*side,1.36,.24,.11,2.7,.86,"a0e2d6")
	for i in 4:
		h.box(n,0,.22+i*.52,.3,1.31,.059,.71,"fff6df")
	fridge=Node3D.new()
	n.add_child(fridge)
	fridge.position=Vector3(-.76,0,.73)
	h.box(fridge,.76,1.36,0,1.54,2.71,.15,"a4e5de")
	h.box(fridge,.76,2,.09,1.53,.036,.03,"62868d")
	h.pod(fridge,1.31,1.46,.12,.105,.62,.13,"fdf3b5")
	for i in 3:h.pod(fridge,.39+i*.29,2.34,.10,.20,.20,.07,["ff7694","ffc15c","877ade"][i])
	for i in 3:
		n=add(["Bacha","Tabla","Batidora"][i],Vector3([.22,2.33,-1.89][i],0,-2.33),Vector2(2.1,1.18))
		h.box(n,0,.49,0,2.06,.98,1.12,"91cabe")
		h.box(n,0,1.02,0,2.11,.13,1.21,"fff4e1")
		for s in [-1,1]:
			var door=Node3D.new()
			n.add_child(door)
			if s==1:door.name="Puerta"
			door.position.x=s*.51
			h.box(door,0,.54,.568,.94,.8,.047,"b8e1cb")
			h.pod(door,-s*.26,.75,.66,.12,.12,.13,"f6bf63")
		if i==0:
			h.pod(n,0,1.09,0,1.11,.15,.81,"789cac")
			h.box(n,0,1.41,-.4,.082,.69,.075,"adbbc9")
			h.box(n,0,1.71,-.19,.082,.079,.49,"adbbc9")
			water=h.box(n,0,1.414,0,.06,.56,.06,"6dd7ef")
			water.hide()
		if i==1:
			h.box(n,0,1.12,0,1.32,.08,.73,"cc8c5c")
			for j in 4:h.pod(n,-.34+j*.235,1.24,.08,.2,.19,.19,"fdb560")
		if i==2:
			h.pod(n,0,1.25,0,.64,.45,.54,"ee7793")
			var glass=h.box(n,0,1.7,0,.49,.61,.43,"acdadd")
			glass.name="Jarra"
			for j in [-1,1]:h.box(n,.32,1.7+.17*j,0,.16,.043,.067,"e67b86")
			h.box(n,.395,1.7,0,.044,.37,.068,"e67b86")
			for j in 4:h.box(n,.14,1.54+j*.102,.224,.089 if j%2 else .14,.012,.012,"ffffff")
			glass.material_override=h.paint("acdadd55",.18)
			glass.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
			h.pod(n,0,1.26,.26,.125,.125,.1,"ffe786")
	# Mesa familiar. Mora come del lado de la pared, mirando a la cámara.
	n=add("Comedor",Vector3(0,0,-2.),Vector2(3.6,1.5))
	h.box(n,0,.8,0,3.5,.13,1.4,"e8aa72")
	h.box(n,0,.875,0,3.56,.04,1.46,"fff0d6")
	h.box(n,0,.899,0,3.5,.012,.5,"9fd9cf")
	for s in [-1,1]:
		h.box(n,1.77*s,.79,0,.02,.17,.5,"9fd9cf")
		for t in [-1,1]:
			h.box(n,1.55*s,.4,.55*t,.16,.8,.16,"d08a5c")
			h.pod(n,1.55*s,.06,.55*t,.24,.13,.24,"b87350")
			h.pod(n,1.12*s,.91,.42*t,.5,.03,.44,["ffb9c8","c9b4f2"][int(s*t>0)])
			h.pod(n,1.12*s,.925,.42*t,.36,.03,.32,"fffaf0")
	h.pod(n,1.18,.98,0,.34,.17,.32,"ffe0a6")
	for i in 5:h.pod(n,1.18+.08*cos(i*1.3),1.07,.08*sin(i*1.3),.13,.13,.13,["f0644f","ffc94d","93cf6a","f79b4b","f0644f"][i])
	h.pod(n,-1.18,1.,0,.17,.24,.17,"b9a2ee")
	for i in 4:h.pod(n,-1.18+.09*cos(i*1.6),1.2+.03*(i%2),.09*sin(i*1.6),.14,.14,.14,["ff9fb4","ffd66e","fff6e2","ff9fb4"][i])
	for s in [-1,1]:
		for t in [-1,1]:h.box(n,.3*s,.29,-1.12+.28*t,.09,.58,.09,"b87350")
	h.pod(n,0,.6,-1.12,.86,.18,.84,"ff9fb4")
	h.pod(n,0,1.,-1.5,.82,.8,.14,"ff9fb4")
	h.pod(n,0,1.04,-1.42,.4,.4,.06,"fff0d6")

func living():
	var n=add("Sofá",Vector3(2.15,0,-6.35),Vector2(3.54,1.58))
	n.rotation.y=PI
	h.pod(n,0,.5,0,3.5,.94,1.54,"bf7098")
	h.pod(n,0,.98,-.44,3.29,1.43,.68,"e694b6")
	for s in [-1,1]:
		h.pod(n,.66*s,.79,.1,1.52,.36,1.16,"ffb8cb")
		h.pod(n,1.4*s,.79,0,.49,.79,1.42,"ec8ab3")
		h.pod(n,.96*s,1.23,-.11,.68,.59,.28,"ffdf91").rotation.z=s*.29
	n=add("Tele",Vector3(2.15,0,-11.91),Vector2(3.54,1.1))
	h.box(n,0,.39,0,3.61,.67,1,"dfa474")
	h.box(n,0,1.8,0,3.41,2.07,.16,"312745")
	screen=h.box(n,0,1.8,.09,3.28,1.96,.03,"403753")
	tv=g.studio.face(n,3.2,1.94,Vector3(0,1.8,.124))
	backlight=OmniLight3D.new()
	n.add_child(backlight)
	backlight.position=Vector3(0,2,-.34)
	backlight.omni_range=3
	backlight.light_color=Color("ec62d8")
	backlight.light_energy=3
	n=add("Consola",Vector3(2.67,.82,-1.95))
	h.box(n,0,0,0,.94,.145,.36,"484063")
	for s in [-1,1]:h.pod(n,.48*s,0,0,.22,.23,.42,"ffbf72")
	n=add("Libros",Vector3(-3.03,0,-12.03),Vector2(2.45,.87))
	for j in 4:
		h.box(n,0,j*.67+.12,0,2.52,.14,.79,"ae7664")
		for i in 9:
			h.box(n,i*.25-1,.41+j*.67,0,.206,.41+.15*sin(i*2+j),.44,g.palette[(i+j)%5])
	update_tv()

func update_tv():
	tv.visible=channel==1
	backlight.visible=channel!=0
	screen.material_override=h.paint("403753" if channel!=2 else "69cbda")

func switch_to(r,loading=false):
	if loading:return
	if not r in g.world.DEST:return
	g.wake()
	g.autofocus()
	g.mora.go(g.world.DEST[r],true)
	g.luma.go(g.world.DEST[r]+Vector3(.6,0,.35),true)
	g.next_cat=g.time+3
	g.say("Vamos a "+r)

func show_food():
	dish.visible=stage>=3
	for n in pear.get_children():
		if n!=dish:n.visible=stage<3
	for n in dish.get_children().slice(2):n.free()
	if stage==3:
		if food==0:
			for i in 3:h.pod(dish,(i-1)*.12,.112,0,.115,.117,.235,"f6df84")
		else:
			h.pod(dish,0,.19,0,.32,.37,.31,"ff94a6" if food==2 else "b4da80")
			h.pod(dish,0,.28,0,.34,.13,.32,"fff8dc")

func interact(k):
	if g.bite_time>0 and k in ["Bacha","Tabla","Batidora","Comedor","Heladera"]:return
	match k:
		"Heladera":
			open=not open
			if fridge_anim:fridge_anim.kill()
			fridge_anim=h.create_tween()
			fridge_anim.tween_property(fridge,"rotation:y", -1.7 if open else 0.,.46)
			if open:g.vida.fridge()
		"Bacha":
			water.show()
			flow=1.4
			g.sound.play("lluvia")
			if stage==4:
				if g.held=="Pera":g.drop(pear.global_position)
				stage=0
				g.pear_spent=true
				pear.hide()
				g.say("¡Todo limpio!")
			elif g.held=="Pera":stage=1;g.say("Ahora a la tabla")
			else:g.say("Traé la fruta")
		"Tabla":
			if stage==1 and g.held=="Pera":stage=2;g.say("¡En trocitos!");g.options("Elegí",["Servir","Batidora"])
			else:g.say("Lavá la fruta en la bacha")
		"Batidora":
			if stage==2 and g.held=="Pera":
				var chef=g.vida.afternoon
				if chef.d.recipe!="" or g.vida.state.plate!="guardado" or g.vida.state.mix:
					g.say("Terminá la receta anterior")
					return
				var liquid="Leche" if "Leche" in g.vida.state.stock or "Leche" in g.vida.state.bag else "Agua"
				if liquid not in g.vida.state.stock and liquid not in g.vida.state.bag:
					g.say("Falta leche o agua")
					return
				g.drop(g.mora.position)
				g.pear_spent=true
				pear.hide()
				stage=0
				g.vida.state.stock.append("Pera")
				chef.d.blend=["Pera",liquid]
				chef.start("Licuado")
				chef.d.stage=3
				g.save()
				chef.detail("Licuado")
			else:g.say("Primero lavá y cortá")
		"Comedor":
			if g.held=="Pera":g.drop(g.furniture.at("Comedor",Vector3(24.,.96,-2.)))
			elif prop_room.Pera==room:g.hold("Pera")
			g.options("A la mesa",["Comer","Soltar"] if g.held=="Pera" else ["Pera"])
		"Sofá":g.mora.position=g.furniture.at("Sofá",Vector3(14.15,.94,-6.46));g.mora.rotation.y=g.furniture.turn("Sofá",PI);g.rest=true;g.sitting=true;g.mora.pose("Sentarse",15)
		"Tele":g.act("TV")
		"Consola":play_memory()
		"Libros":g.draw_panel()
	show_food()

func play_memory():
	g.modal()
	memory=[0,1,2,3,0,1,2,3]
	memory.shuffle()
	buttons.clear()
	first=-1
	lock=false
	for i in 2:
		var row=g.line(g.sheet,190+i*145)
		for j in 4:
			var b=g.button(row,"?",flip.bind(i*4+j))
			b.custom_minimum_size=Vector2(133,131)
			buttons.append(b)
	g.button(g.line(g.sheet,531),"Volver",g.close_panel)
func flip(i):
	if lock or buttons[i].text!="?":return
	buttons[i].text=["♥","★","☀","●"][memory[i]]
	if first<0:first=i;return
	var a=first
	first=-1
	if memory[a]==memory[i]:
		g.sound.play("gato")
		return
	lock=true
	var old=g.sheet
	await h.get_tree().create_timer(.77).timeout
	if is_instance_valid(old) and old==g.sheet:
		buttons[i].text="?"
		buttons[a].text="?"
		lock=false
