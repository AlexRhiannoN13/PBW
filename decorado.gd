extends RefCounted
# Decorado fijo de la casa: lo que cuelga de la pared o del techo y no se puede mover.
# Cada módulo mide lo que ocupa y se esconde solo si un equipo alto queda delante,
# así que la cocina se puede reordenar sin que nada se atraviese.
const TILES=["fff6e2","bfe6da","ffe0c9","d8efe8"]
var g
var h
var modules=[]

func module(parent,x,wide,bottom,top):
	var n=g.world.group(parent,x,0,0)
	modules.append({"n":n,"wide":wide,"bottom":bottom,"top":top})
	return n

func jar(n,x,y,z,c,tall=.26):
	h.pod(n,x,y+tall*.5,z,.21,tall,.21,c)
	h.pod(n,x,y+tall+.02,z,.17,.07,.17,"fff3d6")

func cabinet(parent,x,wide,color):
	var n=module(parent,x,wide,2.36,3.36)
	h.box(n,0,2.86,-2.93,wide-.05,.96,.46,color)
	h.box(n,0,3.37,-2.9,wide,.08,.56,"fff4dc")
	h.box(n,0,2.36,-2.9,wide,.06,.54,"d99a6c")
	var doors=maxi(1,roundi(wide/.62))
	for i in doors:
		var dx=(i-(doors-1)*.5)*(wide-.1)/doors
		h.box(n,dx,2.86,-2.69,(wide-.1)/doors-.07,.82,.04,"dff3e6")
		h.box(n,dx,2.9,-2.665,(wide-.1)/doors-.25,.5,.02,"b4e6e4")
		h.pod(n,dx+.13,2.53,-2.64,.09,.09,.08,"f6bf63")
	# Tira de luz cálida sobre la mesada.
	h.box(n,0,2.32,-2.76,wide-.2,.03,.08,"fff0b8")

func shelf(parent,x,wide):
	var n=module(parent,x,wide,1.62,2.3)
	h.box(n,0,1.66,-2.98,wide,.06,.32,"d99a6c")
	for i in 5:jar(n,(i-2)*wide*.17,1.69,-2.98,["ff9d8a","ffd66e","8fd3b6","c3a4ef","f7a8c4"][i],.2+.05*(i%2))

func tiles(parent):
	for j in 4:
		for i in 24:
			var x=(i-11.5)*.49
			if absf(x)<1.72 and j>0:continue
			h.box(parent,x,1.3+j*.27,-3.135,.47,.25,.04,TILES[(i+j*2+int(i%3==0))%4])

func kitchen():
	var rear=null
	for n in g.world.rear:
		if absf(n.position.x-24.)<.1:rear=n
	var skin=g.world.group(rear,0,0,0)
	tiles(skin)
	cabinet(rear,-2.33,1.24,"8ed0bf")
	cabinet(rear,-3.62,1.24,"8ed0bf")
	cabinet(rear,2.4,1.24,"8ed0bf")
	# Alacena angosta arriba de la heladera.
	var over=module(rear,-5.06,1.5,2.9,3.36)
	h.box(over,0,3.12,-2.9,1.46,.46,.5,"8ed0bf")
	for s in [-1,1]:
		h.box(over,s*.36,3.12,-2.63,.64,.35,.04,"dff3e6")
		h.pod(over,s*.12,3.05,-2.59,.08,.08,.08,"f6bf63")
	# Barral con utensilios bajo la alacena.
	var rail=module(rear,2.4,1.1,1.6,2.2)
	h.box(rail,0,2.14,-3.02,1.1,.04,.04,"e5a75f")
	for i in 5:
		var x=(i-2)*.22
		h.box(rail,x,1.99,-3.,.035,.26,.03,["d98f5c","a9b7c9"][i%2])
		h.pod(rail,x,1.82,-3.,.15,.14 if i%2 else .2,.05,["f0b878","c9d5e4","ff9d8a","c9d5e4","8fd3b6"][i])
	# Columna de despensa en la esquina.
	var pantry=g.world.group(h,29.33,0,-11.98)
	h.blocks.append([pantry,Vector2(1.02,1.)])
	h.box(pantry,0,1.35,-.38,1.,2.7,.1,"6fb9ab")
	for s in [-1,1]:h.box(pantry,s*.46,1.35,0,.08,2.7,.84,"8ed0bf")
	h.box(pantry,0,2.72,0,1.06,.1,.94,"fff4dc")
	for j in 5:
		h.box(pantry,0,.08+j*.56,0,.9,.06,.8,"ecc08c")
		for i in 3:
			if j==4:h.pod(pantry,(i-1)*.27,.5+j*.56-.18,.1,.24,.3,.24,["81be84","ffb0c4","81be84"][i])
			elif (i+j)%3==0:h.box(pantry,(i-1)*.28,.27+j*.56,.12,.22,.32,.24,g.palette[(i+j)%5])
			else:jar(pantry,(i-1)*.28,.12+j*.56,.14,["ff9d8a","ffd66e","c3a4ef","8fd3b6"][(i*2+j)%4])
	# Reloj y banderines.
	var wall=g.world.group(rear,0,0,0)
	for i in 13:
		var x=(i-6)*.82
		h.box(wall,x,3.5-.05*cos(i*PI),-2.6,.3,.26,.03,["ff9fb4","ffd66e","8fd3b6","b9a2ee"][i%4]).rotation.z=PI/4
	h.box(wall,0,3.6,-2.62,10.6,.03,.03,"fff4dc")
	# Tres lámparas sobre la barra.
	for i in 3:
		var hang=g.world.group(h,24.+(i-1)*1.25,0,-8.)
		hang.set_meta("oclusion","unidad")
		h.box(hang,0,3.35,0,.03,1.,.03,"8a5a5a")
		h.pod(hang,0,2.82,0,.62,.36,.62,["ff9d8a","ffd66e","8fd3b6"][i])
		h.pod(hang,0,2.68,0,.3,.2,.3,"fff6cf")
	g.furniture.weld(skin)
	g.furniture.weld(pantry)
	for m in modules:g.furniture.weld(m.n)
	fit()

# Alto y ancho reales de lo que esté contra la pared del fondo.
func fit():
	for m in modules:
		var x=m.n.global_position.x
		var hidden=false
		for k in ["Horno","Heladera"]:
			var n=h.items[k]
			if n.global_position.z>-10.6:continue
			var wide=1.47 if k=="Horno" else 1.51
			var high=3.7 if k=="Horno" else 2.76
			if absf(n.global_position.x-x)<(wide+m.wide)*.5-.03 and high>m.bottom:hidden=true
		m.n.visible=not hidden

func install(game):
	g=game
	h=g.home
	kitchen()
