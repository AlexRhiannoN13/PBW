extends RefCounted
var g
var h
var shape=0
var draft=0
var tint=0
var rug
var marks=[]
var root
var frame
var blankets
var hidden=false

func init(game):
	g=game
	h=g.home
	for n in h.get_children():
		if n is MeshInstance3D and n.position.y>0 and n.position.y<.06 and n.scale.y<.1:n.hide();n.set_meta("legacy",true)
	root=Node3D.new()
	h.add_child(root)
	for i in 13:
		var lamp=h.pod(h.wall,-4.2+i*.7,3.49-.23*sin(PI*i/12),-2.79,.104,.13,.104,"ffe78b")
		marks.append(lamp)
	frame=h.box(h.wall,-2.49,2.42,-2.958,1.51,1,.09,"fff4cb")
	g.studio.face(frame,1.41,.89,Vector3(0,0,.6)).scale=Vector3(1./1.51,1,1)
	blankets=h.pod(h.items.Cama,0,.692,.42,1.66,.145,1.16,"ed97ba")
	draw_rug()

func draw_rug():
	for n in root.get_children():n.free()
	var c=(g.custom if g.active else g.palette)[tint]
	match draft:
		0,1:
			var w=4.0 if draft==0 else 2.8
			h.pod(root,0,.019,.45,w,.047,2.81,c)
			h.pod(root,0,.026,.45,w-.22,.045,2.58,"ffecd8")
			h.pod(root,0,.031,.45,w-.37,.044,2.44,c)
		2:
			for i in 8:
				h.pod(root,cos(i*PI/4)*1.05,.018,.45+sin(i*PI/4)*.87,1.57,.062,1.3,c)
			h.pod(root,0,.031,.45,1.65,.053,1.39,"ffefa3")
		3:
			h.box(root,0,.021,.45,3.92,.036,2.33,c)
			for i in 9:
				for s in [-1,1]:h.box(root,(i-4)*.42,.018,.45+1.22*s,.22,.029,.24,"fff7e4")
		4:
			h.pod(root,0,.019,.45,4.06,.059,2.8,c)
			for i in 3:
				var z=.38+.31*cos(i*3)
				h.pod(root,i-1,.048,z,.58,.021,.46,"fff4df")
				for j in 3:h.pod(root,i-1+(j-1)*.194,.046,z-.31+.08*abs(j-1),.16,.022,.16,"fff4df")

func panel():
	g.modal("00000000")
	var bar=g.line(g.sheet,24)
	for k in ["Óvalo","Círculo","Flor","Recta","Huellas"]:
		g.button(bar,k,choose.bind(bar.get_child_count()))
	bar=g.line(g.sheet,595)
	for i in 5:g.button(bar," ",shade.bind(i),(g.custom if g.active else g.palette)[i])
	g.button(bar,"Cancelar",finish.bind(false))
	g.button(bar,"Listo",finish.bind(true),"a5eccc")
func shade(i):tint=i;draw_rug()
func choose(i):draft=i;draw_rug()
func finish(ok):
	if ok:shape=draft;g.color=tint
	else:draft=shape;tint=g.color;draw_rug()
	g.close_panel()
	g.save()
