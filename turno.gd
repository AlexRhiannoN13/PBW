extends "res://tarjeta.gd"
# Esperar el turno en cualquier mostrador: Mora entra en la misma fila que los vecinos.
var fila
var luego=Callable()
var yo={}
var saludados=[]
func setup(game):
	g=game
	yo={"n":g.mora,"propio":true}
func pedir(f,then):
	soltar()
	if f.gente.is_empty():
		f.entrar(yo)
		fila=f
		then.call()
		return
	if not f.entrar(yo):
		g.say("¡Cuánta gente! Probemos en un ratito")
		return
	fila=f
	luego=then
	saludados.clear()
	g.mora.go(f.punto(yo))
	open_card(f.nombre)
	# De costado a la fila: así nadie tapa a nadie.
	var row=f.puntos[1]-f.puntos[0]
	var side=atan2(row.z,-row.x)
	g.yaw=side if absf(angle_difference(side,g.yaw))<PI/2. else side+PI
	g.radius=maxf(g.radius,9.)
# Lo llama quien atiende cuando termina, y también cerrar la espera.
func soltar():
	if fila:fila.salir(yo)
	fila=null
func closed():
	if luego.is_valid():
		luego=Callable()
		soltar()
	g.autofocus()
func late(_dt):
	if fila==null:return
	var here=fila.punto(yo)
	var gap=Vector2(g.mora.position.x-here.x,g.mora.position.z-here.z).length()
	if gap>.3 and g.mora.path.is_empty():g.mora.go(here)
	elif gap<=.3:
		var d=fila.mira-g.mora.position
		g.mora.rotation.y=lerp_angle(g.mora.rotation.y,atan2(d.x,d.z),.15)
		if fila.puesto(yo)==0:
			var then=luego
			luego=Callable()
			g.sound.play("timbre")
			leave()
			then.call()
# La cámara mira a quienes esperan juntos, no solo a Mora.
func foco():
	if fila==null:return null
	return fila.puntos[0].lerp(fila.punto(yo),.5)+Vector3(0,.4,0)
func lugar(i):return Vector2(26+i*34,46)
func toca(p,_id):
	for i in fila.gente.size():
		var a=fila.gente[i]
		if a.has("k") and lugar(i).distance_to(p)<17.:
			burst(lugar(i),12,["ff5f86","ffb0c8"])
			g.sound.play("clic")
			g.gente.globo(a,"Saludar",2.)
			if a.k not in saludados:
				saludados.append(a.k)
				g.gente.sumar(a.k,1)
func pinta():
	if fila==null:return
	rect(0,66,160,8,"e9c9a5",3)
	for i in fila.gente.size():
		var a=fila.gente[i]
		var p=lugar(i)+Vector2(0,1.2*sin(clock*4.+i))
		if a.has("k"):g.amigos.cara_en(self,a.k,p,12.)
		else:
			dot(p,16,"ffbe4d")
			icon("Mora",p,28)
	line(Vector2(20,86),Vector2(136,86),"e3d3ff",4)
	var u=1.-clampf(float(fila.puesto(yo))/4.,0.,1.)
	line(Vector2(136,86),Vector2(136-116*u,86),"8fd86f",4)
