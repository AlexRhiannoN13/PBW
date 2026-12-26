extends RefCounted

const PORTAL=Vector3(9.6,.055,13.4)
const CONTACTS=["Leo","Sol","Alma"]
const CARDS=["¡Hola! ¿Cómo estás?","¡Vení a jugar!","¡Te invito a mi fiesta!"]
var g
var panels=[]
var opening=0.
var manual=false
var stay=0.
var lid
var flag
var mail=[]
var pending=[]
var sent=[]
var post
var letter
var phase="idle"
var timer=0.
var read_index=-1

func install(game):
	g=game
	var home=g.home
	var gate=home.group("Portón",PORTAL)
	g.city.sections["Portón"]=PORTAL-Vector3(0,0,1.1)
	for side in [-1,1]:
		var leaf=g.world.group(gate,0,0,.17)
		panels.append(leaf)
		for i in 6:
			var x=side*(.14+.266*i)
			var height=1.05+.19*cos(i*.48)
			home.box(leaf,x,height*.5,0,.243,height,.09,"cb824f" if i%2 else "e99a5e")
			home.pod(leaf,x,height,0,.243,.19,.09,"f7bb77")
			for y in [.24,.78]:home.pod(leaf,x,y,.08,.06,.06,.05,"775251")
		for y in [.24,.78]:home.box(leaf,side*.8,y,-.06,1.59,.13,.08,"93573d")
		home.box(leaf,side*.8,.51,-.11,1.56,.098,.066,"ae663f").rotation.z=side*.35
		home.pod(leaf,side*.16,.56,.12,.12,.12,.12,"ffdf86")
		home.box(gate,side*1.72,.59,0,.21,1.18,.24,"f6d6a2")
		home.pod(gate,side*1.72,1.22,0,.31,.31,.31,"ffb052")
	var bell=home.group("Timbre",Vector3(11.32,1.01,13.69))
	home.box(bell,0,0,0,.32,.43,.14,"5a5974")
	home.pod(bell,0,0,.09,.23,.23,.11,"ffd057")
	g.city.sections.Timbre=Vector3(11.32,0,14.22)
	var box=home.group("Buzón",Vector3(7.15,0,12.97),.72,.57)
	g.city.sections["Buzón"]=Vector3(7.2,0,12.)
	home.box(box,0,.59,0,.13,1.18,.14,"985338")
	home.box(box,0,1.22,0,.86,.59,.56,"e95f6b")
	home.pod(box,0,1.49,0,.86,.3,.56,"ff9691")
	home.box(box,0,1.3,.29,.56,.084,.021,"5b3948")
	home.box(box,0,1.22,-.29,.7,.46,.03,"68324e")
	lid=g.world.group(box,0,.96,-.32)
	home.box(lid,0,.26,0,.8,.55,.055,"f87977")
	home.pod(lid,0,.4,-.06,.13,.13,.09,"ffe494")
	flag=g.world.group(box,.47,1.27,0)
	home.box(flag,0,.23,0,.05,.49,.058,"834756")
	home.box(flag,.12,.42,0,.24,.15,.07,"ffdd63")
	g.city.person("Cartera",14.6,14.34,"579fd7")
	post=g.city.people.pop_back()
	post[0].hide()
	letter=g.world.group(post[0],.38,.85,.27)
	home.box(letter,0,0,0,.44,.32,.045,"fff0cb")
	for d in [-1,1]:home.box(letter,d*.1,0,-.03,.25,.024,.02,"cd9779").rotation.z=.63*d
	home.pod(letter,0,0,-.046,.09,.09,.04,"ed6471")
	for i in 9:
		for side in [-1,1]:
			var x=9.6+side*1.18
			var z=4.1+i*.97
			home.pod(g.world.outdoor,x,.056,z,.25,.15,.38,"ffe8a5")
			if i%2:
				for j in 3:home.pod(g.world.outdoor,x+side*(.25+j*.17),.13,z+.11*sin(j),.28,.32,.26,"82bd63")
				home.pod(g.world.outdoor,x+side*.45,.32,z,.19,.17,.19,"ff97ac")
	mail=[["Luma","¡Bienvenida a casa!"]]

func request_passage(point,margin):
	if absf(point.z-13.57)>.13+margin or absf(point.x-9.6)>1.64+margin:return true
	stay=1.4
	return opening>=.999 or absf(point.x-9.6)+margin<opening*1.6

func tick(dt):
	stay=maxf(0.,stay-dt)
	var occupied=false
	for actor in [g.mora,g.luma]:
		if absf(actor.position.x-9.6)<1.88 and absf(actor.position.z-13.57)<.48:occupied=true
	var target=1. if occupied or manual or stay>0 else 0.
	if target!=opening:
		if opening in [0.,1.]:g.sound.play("madera")
		opening=move_toward(opening,target,dt*1.45)
		for i in 2:panels[i].position.x=(2*i-1)*1.65*opening
	flag.rotation.z=move_toward(flag.rotation.z,0. if read_index<mail.size()-1 else PI*.5,dt*4.)
	var reading=g.sheet and g.sheet.has_meta("correo")
	lid.rotation.x=move_toward(lid.rotation.x,-1.45 if reading else 0.,dt*4.)
	if pending.is_empty():return
	timer+=dt
	var actor=post[0]
	match phase:
		"idle":
			if timer<3:return
			actor.show()
			letter.visible=pending[0].size()==2
			phase="arrival"
			timer=0.
		"arrival","return":
			var dest=Vector3(7.15,.055,14.12) if phase=="arrival" else Vector3(14.6,.055,14.34)
			actor.position=actor.position.move_toward(dest,dt*1.85)
			actor.rotation.y= -PI/2 if phase=="arrival" else PI/2
			for i in 2:
				post[3][i][1].rotation.x=.58*sin(timer*9+i*PI)
				post[3][i][0].rotation.x=-.38*sin(timer*9+i*PI)
			if actor.position.distance_to(dest)<.01:
				timer=0.
				if phase=="arrival":
					phase="deliver"
					actor.rotation.y=PI
				else:
					actor.hide()
					var done=pending.pop_front()
					if done.size()==3:reply(done)
					phase="idle"
		"deliver":
			var u=smoothstep(0.,1.,timer)
			var pickup=pending[0].size()==3
			letter.show()
			letter.position=Vector3(.38,.85,.27).lerp(Vector3(0,1.23,.86),1.-u if pickup else u)
			post[3][1][0].rotation.x=-1.85*sin(PI*u)
			if u>=1.:
				letter.visible=pickup
				letter.position=Vector3(.38,.85,.27)
				if pickup:g.say("¡La cartera recogió tu carta!")
				else:
					mail.append(pending[0])
					g.sound.play("timbre")
					g.say("¡Llegó una carta!")
				phase="return"
				timer=0.
				g.save()

func use(key):
	match key:
		"Portón":
			manual=not manual
			if not manual:stay=0.
			g.say("¡Pasá!" if manual else "Cerrando el portón")
		"Timbre":
			g.sound.play("timbre")
			g.say("¡Din don!")
		"Buzón":inbox()
		_:return false
	return true

func panel(title):
	g.vida.panel(title)
	g.sheet.set_meta("correo",true)
	g.vida.btn(g.vida.row(4),"Listo",g.vida.close)

func inbox():
	panel("Mis cartas")
	if mail.size()>0:g.vida.btn(g.vida.row(0),"Leer  ·  "+str(mail.size()),read.bind(mail.size()-1),"ffddad")
	g.vida.btn(g.vida.row(1),"Enviar carta",contacts,"b3edda")
	if pending.size()>0:g.vida.btn(g.vida.row(2),"En camino  ·  "+str(pending.size()),outbox)

func outbox():
	panel("En camino")
	g.vida.btn(g.vida.row(1),pending[0][0]+"  ·  "+pending[0][1],inbox)

func read(i):
	read_index=maxi(read_index,i)
	panel("De "+mail[i][0]+"  ·  "+str(i+1)+" / "+str(mail.size()))
	g.vida.btn(g.vida.row(1),mail[i][1],inbox,"fff1c2")
	var bar=g.vida.row(2)
	if i>0:g.vida.btn(bar,"Anterior",read.bind(i-1))
	if i+1<mail.size():g.vida.btn(bar,"Siguiente",read.bind(i+1))
	g.vida.btn(g.vida.row(3),"Responder",contacts)
	g.save()

func contacts():
	panel("¿A quién le escribimos?")
	for i in CONTACTS.size():g.vida.btn(g.vida.row(i),CONTACTS[i],compose.bind(CONTACTS[i]),"ffc3d6")

func compose(who):
	panel("Para "+who)
	for i in CARDS.size():g.vida.btn(g.vida.row(i),CARDS[i],send.bind(who,i),"bdeae5")

func reply(done):
	sent.append(done.slice(0,2))
	var i=CARDS.find(done[1])
	pending.append([done[0],["¡Muy bien! Te mando un abrazo.","¡Me encantaría jugar con vos!","¡Gracias por invitarme a tu fiesta!"][i]])

func send(who,i):
	pending.append([who,CARDS[i],"enviar"])
	g.vida.close()
	g.say("¡Carta enviada a "+who+"!")
	g.save()

func save_into(data):
	var queue=pending.duplicate(true)
	if phase=="return" and queue[0].size()==2:queue.pop_front()
	data["entrada"]={"cartas":mail,"enviadas":sent,"cola":queue,"leida":read_index,"abierto":manual}

func restore(data):
	var saved=data.get("entrada")
	if not saved is Dictionary:return
	for key in ["cartas","cola","enviadas"]:
		var list=saved.get(key)
		if not list is Array:continue
		var valid=list.filter(func(row):return row is Array and (row.size()==2 or (key=="cola" and row.size()==3 and row[1] in CARDS)) and row[0] is String and row[1] is String)
		if key=="cartas":mail=valid
		elif key=="enviadas":sent=valid
		else:pending=valid
	if saved.get("leida") is float or saved.get("leida") is int:read_index=clampi(int(saved.leida),-1,mail.size()-1)
	manual=saved.get("abierto",false)==true
