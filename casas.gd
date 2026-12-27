extends RefCounted
# Casas de los vecinos: cada una tiene su rincón propio, que se usa, y una repisa con lo que Mora regaló.
var g
var repisas={}
const RINCON={"Alma":"Biblioteca","Teo":"Robots","Iris":"Plantas","Dante":"Metegol","Uma":"Mascotas","Ciro":"Cocina","Ana":"Pintura","Max":"Estrellas","Inés":"Piano","Paz":"Té"}
func build(game):
	g=game
	var c=g.city
	var o=g.house
	for k in g.city.residents:
		var home=g.city.residents[k].home
		var x=home.x
		var z=home.z-.36
		var back=g.city.residents[k].fondo
		var key="Casa de "+k
		var n=c.prop(key,x,z+back-.75,1.7,.8)
		c.sections[key]=Vector3(x,.055,z+back-1.75)
		n.rotation.y=PI
		match k:
			"Alma":
				for y in [.1,.65,1.2,1.75]:c.b(n,0,y,-.1,1.7,.08,.5,"c98354")
				for s in [-1,1]:c.b(n,s*.84,.95,-.1,.08,1.75,.5,"a8673f")
				for i in 21:c.b(n,-.68+(i%7)*.22,.36+floori(i/7.)*.55,-.08,.15,.4,.32,o.accent[(i*3)%5])
			"Teo":
				c.b(n,0,.8,0,1.7,.1,.8,"8fa6c4")
				o.table_legs(n,.75,.3,.78,"5a6f8c")
				for i in 2:
					var robot=c.node(n,-.4+i*.8,.85,0)
					robot.scale=Vector3.ONE*1.3
					g.obras.model(robot,"Robot",["6fd0ff","ffd257"][i])
			"Iris":
				for i in 6:
					var pot=c.node(n,-.62+(i%3)*.62,.1+.55*floori(i/3.),-.2+.4*(1-floori(i/3.)))
					c.e(pot,0,.14,0,.36,.34,.36,o.accent[i%5])
					for j in 4:c.e(pot,.1*cos(j*1.6),.42+.07*j,.1*sin(j*1.6),.24,.24,.24,["6fbf72","8fd07a","ff9fbe","5aa56a"][j])
				c.b(n,0,.55,-.25,1.8,.07,.4,"c98354")
			"Dante":
				c.b(n,0,.7,0,1.7,.3,.9,"c98354")
				c.b(n,0,.86,0,1.5,.04,.7,"58b06a")
				for i in 4:
					c.b(n,-.6+i*.4,1.02,0,.03,.03,1.3,"dfe6ee")
					for j in 3:c.e(n,-.6+i*.4,.96,-.22+j*.22,.1,.2,.1,["ff6f86","6fa8ff"][i%2])
				for s in [-1,1]:
					for t in [-1,1]:c.b(n,s*.7,.3,t*.32,.12,.6,.12,"8a4f36")
			"Uma":
				c.e(n,0,.16,0,1.5,.34,1.1,"ffb0c8")
				c.e(n,0,.26,0,1.2,.26,.85,"fff6de")
				for i in 2:
					var pet=c.node(n,-.3+i*.6,.26,0)
					pet.scale=Vector3.ONE*.7
					c.animal(pet,["c98354","fff0d6"][i])
			"Ciro":
				c.b(n,0,.45,0,1.7,.9,.8,"ff9d6b")
				c.b(n,0,.93,0,1.8,.08,.88,"fff6de")
				for s in [-1,1]:g.musica.drum(n,s*.4,1.,0,.44,.06,"4a3f5a")
				g.musica.drum(n,-.4,1.16,0,.42,.28,"ff6f86")
				c.b(n,0,.45,.41,1.,.55,.04,"4a3f5a")
			"Ana":
				for s in [-1,1]:c.b(n,s*.36,.9,0,.09,1.85,.09,"c37852").rotation.z=s*.16
				c.b(n,0,1.25,.08,1.4,1.,.07,"fff6de")
				for i in 5:c.e(n,-.42+i*.21,1.25+.2*sin(i*2.),.13,.26,.26,.04,o.accent[i])
			"Max":
				for i in 3:c.b(n,.24*cos(i*TAU/3.),.5,.24*sin(i*TAU/3.),.08,1.05,.08,"5a3f8c").rotation=Vector3(sin(i*TAU/3.)*.32,0,-cos(i*TAU/3.)*.32)
				var tube=c.node(n,0,1.14,0)
				tube.rotation.x=-.6
				c.b(tube,0,0,.1,.26,.26,1.2,"6fd0ff")
				c.b(tube,0,0,.72,.34,.34,.16,"ffd257")
				for i in 3:c.e(n,-.7+i*.7,2.2+.2*sin(i*2.),-.1,.3-.05*i,.3-.05*i,.3-.05*i,["ffd257","ff9d6b","8fd3b6"][i])
			"Inés":
				c.b(n,0,.55,-.12,1.7,1.1,.5,"b39cf5")
				c.b(n,0,.72,.24,1.6,.08,.36,"fff6de")
				for i in 9:c.b(n,-.7+i*.175,.78,.18,.07,.06,.2,"4a3f5a")
			"Paz":
				g.musica.drum(n,0,.42,0,1.3,.08,"ffe0b1")
				c.b(n,0,.2,0,.2,.4,.2,"c98354")
				c.e(n,0,.62,0,.38,.34,.34,"8fd3b6")
				c.e(n,.24,.64,0,.2,.08,.08,"8fd3b6")
				for s in [-1,1]:c.e(n,s*.4,.52,.16,.18,.14,.18,"ff9fbe")
		var board=c.node(g.city,x-g.city.residents[k].ancho*.5+.28,1.7,z+.2)
		board.rotation.y=PI*.5
		c.b(board,0,0,.12,1.5,.07,.34,"fff6de")
		var things=c.node(board,0,.05,.12)
		repisas[k]=things
	refresh()
func refresh():
	for k in repisas:
		for n in repisas[k].get_children():n.free()
		var list=g.gente.regalos.get(k,[]).slice(-3)
		for i in list.size():
			if not list[i] in g.obras.OBRAS:continue
			var n=g.city.node(repisas[k],-.45+i*.45,0,0)
			n.scale=Vector3.ONE*.72
			g.obras.model(n,list[i],g.obras.OBRAS[list[i]])
func use(key):
	if not key.begins_with("Casa de "):return false
	var k=key.trim_prefix("Casa de ")
	if not RINCON.has(k):return false
	# Usar sus cosas en su casa también es compartir.
	if g.gente.todos[k].estado in ["casa","puerta"]:
		g.gente.sumar(k,1)
		g.gente.globo(g.gente.todos[k],g.gente.PERSONAS[k].gustos[0],3.)
	match k:
		"Alma":g.cuentos.virtual()
		"Teo":g.obras.craft("Robot")
		"Iris":g.chef.play("Regar",func():g.world.fun=1.;g.say("¡Crecieron un montón!"))
		"Dante":g.salon.open("Metegol")
		"Uma":g.vete.abrir("Perro" if randf()<.5 else "Conejo")
		"Ciro":g.chef.play("Pochoclos",func():g.world.food=1.;g.vida.state.bag.append("Galleta");g.say("¡Ciro te convidó galletas!"))
		"Ana":g.draw_panel()
		"Max":g.cielo.virtual()
		"Inés":g.musica.virtual("Piano")
		"Paz":
			g.mostrador.abrir("Café")
	return true
