extends Node
var music=AudioStreamPlayer.new()
var fx=AudioStreamPlayer.new()
var weather=AudioStreamPlayer.new()
var bank={}
var motors={}
func motor(key,on,distance):
	var player=motors[key]
	player.volume_db=fx.volume_db-3.-distance*1.6
	if on and distance<14.:
		if not player.playing:player.play()
	else:player.stop()

func _exit_tree():
	for player in motors.values():player.stop()
	for r in fondos.values():r[0].stop()
	for p in [music,fx,weather]+voices:p.stop()

func setup():
	for p in [music,fx,weather]:add_child(p)
	music.stream=load("res://luna.ogg")
	music.stream.loop=true
	music.play()
	for k in ["campana","hornalla","lavadora","licuadora","microondas","paso","pasto","gato","guau","clic","lluvia","madera","comer","timbre","tecla","agua"]:
		var samples=22050 if k in ["lluvia","microondas","campana","hornalla","lavadora","licuadora"] else (8200 if k in ["gato","timbre","guau"] else 2700)
		var bytes=PackedByteArray()
		bytes.resize(samples*2)
		var phase=0.
		var low=0.
		for i in samples:
			var x=float(i)/samples
			var noise=randf_range(-1,1)
			low=lerpf(low,noise,.22)
			var a=noise*.18
			match k:
				"campana":a=.14*low+.062*sin(TAU*x*85)
				"hornalla":a=.088*low+.014*noise+.027*sin(TAU*x*63)
				"lavadora":a=(.11*sin(TAU*x*67)+.13*low)*(.68+.32*sin(TAU*x))
				"licuadora":a=.095*sin(TAU*x*166+sin(TAU*x*4))+.14*low+.032*sin(TAU*x*336)
				"microondas":a=.13*sin(TAU*x*97)+.06*sin(TAU*x*194)+.035*low
				"paso":a=low*.095*sin(PI*x)**2
				"pasto":a=(.012*noise+.04*low)*sin(PI*x)**2
				"gato":
					phase+=TAU*(480+270*sin(PI*x))/22050
					a=.33*sin(phase)+.08*sin(2*phase)
				"guau":
					# Dos ladriditos agudos de cachorra.
					var u=fmod(x,.45)/.45
					phase+=TAU*(780.-420.*u)/22050
					a=(.3*sin(phase)+.17*sin(2.*phase)+.08*noise)*minf(1.,u*14.)*exp(-u*6.)*float(x<.9)
				"tecla":a=(.11*noise+.12*sin(.39*i))*exp(-x*13)
				"agua":a=low*.35+.14*sin(.12*i+x*x*180.)
				"clic":a=.27*sin(.24*i)
				"timbre":a=.26*sin(.22*i)+.11*sin(.444*i)
				"madera":a=.35*sin(.068*i)+low*.25
				"lluvia":a=.19*low+.046*noise
			if k not in ["lluvia","microondas","campana","hornalla","lavadora","licuadora"]:a*=sin(PI*x) if k=="gato" else 1. if k=="guau" else (1-x)**3
			bytes.encode_s16(i*2,int(a*29000))
		var s=AudioStreamWAV.new()
		s.mix_rate=22050
		s.format=AudioStreamWAV.FORMAT_16_BITS
		s.data=bytes
		if k in ["lluvia","microondas","campana","hornalla","lavadora","licuadora"]:
			s.loop_mode=AudioStreamWAV.LOOP_FORWARD
			s.loop_end=samples
		bank[k]=s
	for key in ["campana","hornalla","lavadora","licuadora"]:
		var player=AudioStreamPlayer.new()
		add_child(player)
		player.stream=bank[key]
		motors[key]=player
	weather.stream=bank.lluvia
func levels(m,e,r):
	music.volume_db=linear_to_db(maxf(.00001,m*.45))
	fx.volume_db=linear_to_db(maxf(.00001,e*.62))
	weather.volume_db=fx.volume_db
	if r and not weather.playing:weather.play()
	if not r:weather.stop()
func play(k):
	if k=="lluvia":get_tree().create_timer(1.6,false).timeout.connect(stop_water)
	fx.stream=bank[k]
	fx.pitch_scale=randf_range(.91,1.1)
	fx.play()
func stop_water():
	if fx.stream==bank.lluvia:fx.stop()

# Instrumentos: varias notas a la vez, sintetizadas la primera vez que se usan.
const TAMBORES=["bombo","caja","platillo","tom","choque"]
var voices=[]
var next_voice=0
func instrument(kind):
	for k in TAMBORES if kind=="bateria" else [kind]:tone(k)

func note(kind,pitch):
	if voices.is_empty():
		for i in 10:
			var player=AudioStreamPlayer.new()
			add_child(player)
			voices.append(player)
	var player=voices[next_voice]
	next_voice=(next_voice+1)%voices.size()
	player.stream=tone(kind)
	player.pitch_scale=pitch
	player.volume_db=fx.volume_db+2.
	player.play()

# Todas las notas afinadas parten del do central; el tono se cambia al tocar.
func tone(kind):
	var key="nota_"+kind
	if bank.has(key):return bank[key]
	var rate=22050.
	var samples=int(rate*{"piano":1.1,"xilo":.7,"cuerda":1.2,"coro":.6,"platillo":.35,"choque":.9}.get(kind,.4))
	var bytes=PackedByteArray()
	bytes.resize(samples*2)
	var string=PackedFloat32Array()
	var size_now=roundi(rate/261.63)
	if kind=="cuerda":
		for i in size_now:string.append(randf_range(-1.,1.))
	var low=0.
	var phase=0.
	for i in samples:
		var t=i/rate
		var w=TAU*261.63*t
		var a=0.
		match kind:
			"piano":a=(.5*sin(w)+.2*sin(2.*w)*exp(-3.*t)+.11*sin(3.*w)*exp(-5.*t)+.05*sin(4.*w)*exp(-8.*t))*exp(-3.2*t)
			"xilo":a=(.5*sin(2.*w)+.2*sin(8.*w)*exp(-26.*t))*exp(-7.*t)
			"coro":
				var vib=w+.25*sin(TAU*5.5*t)
				a=(.3*sin(vib)+.2*sin(2.*vib)+.14*sin(3.*vib)+.05*sin(4.*vib))*minf(1.,t*28.)
			"cuerda":
				var j=i%size_now
				a=string[j]*.55
				string[j]=(string[j]+string[(j+1)%size_now])*.498
			"bombo":
				phase+=TAU*(46.+110.*exp(-28.*t))/rate
				a=.85*sin(phase)*exp(-9.*t)
			"tom":
				phase+=TAU*(105.+80.*exp(-16.*t))/rate
				a=.7*sin(phase)*exp(-9.*t)
			"caja":a=(.4*randf_range(-1.,1.)+.3*sin(TAU*185.*t))*exp(-17.*t)
			_:
				var n=randf_range(-1.,1.)
				a=(n-low)*.34*exp(-(5. if kind=="choque" else 15.)*t)
				low=n
		a*=clampf(float(samples-i)/900.,0.,1.)
		bytes.encode_s16(i*2,int(clampf(a,-1.,1.)*27000))
	var s=AudioStreamWAV.new()
	s.mix_rate=int(rate)
	s.format=AudioStreamWAV.FORMAT_16_BITS
	s.data=bytes
	bank[key]=s
	return s

# ---------- Sonidos de la ciudad ----------
# Fondos que suben y bajan según qué hay cerca, y sonidos sueltos (risas, rebotes, timbres).
var fondos={}
var metas={}
const RATE=22050.
func onda(k):
	if bank.has("c_"+k):return bank["c_"+k]
	var secs={"murmullo":3.2,"pajaros":4.6,"ciudad":2.4,"risa":.95,"rebote":.16,"bici":.55,"ladrido":.34,"pato":.3}[k]
	var n=int(RATE*secs)
	var data=PackedFloat32Array()
	data.resize(n)
	var rng=RandomNumberGenerator.new()
	rng.seed=hash(k)
	match k:
		"murmullo":
			# Muchas voces suaves: sílabas con dos resonancias, repartidas en el tiempo.
			for v in 46:
				var at=rng.randi()%n
				var size_now=int(RATE*rng.randf_range(.09,.2))
				var pitch=rng.randf_range(150.,330.)
				var form=rng.randf_range(420.,900.)
				var level=rng.randf_range(.02,.055)
				for i in size_now:
					var t=i/RATE
					var env=sin(PI*i/size_now)
					data[(at+i)%n]+=level*env*env*(sin(TAU*pitch*t+.5*sin(TAU*5.*t))+.6*sin(TAU*form*t)*sin(TAU*pitch*t))
		"pajaros":
			for v in 11:
				var at=rng.randi()%n
				var pitch=rng.randf_range(2100.,3900.)
				for c in rng.randi_range(2,4):
					var phase=0.
					var size_now=int(RATE*rng.randf_range(.05,.1))
					for i in size_now:
						var u=i/float(size_now)
						phase+=TAU*(pitch*(1.+.22*sin(u*PI*(1.5 if c%2 else 2.5))))/RATE
						data[(at+int(c*RATE*.13)+i)%n]+=.05*sin(phase)*sin(PI*u)
		"ciudad":
			var low=0.
			for i in n:
				low=lerpf(low,rng.randf_range(-1.,1.),.03)
				data[i]=low*.32*sin(PI*i/n)
		"risa":
			var phase=0.
			for i in n:
				var t=i/RATE
				var beat=fmod(t*6.4,1.)
				phase+=TAU*(430.-120.*t+90.*(1.-beat))/RATE
				data[i]=.16*(sin(phase)+.45*sin(phase*2.)+.2*sin(phase*3.))*exp(-beat*4.)*minf(1.,beat*14.)*(1.-t/secs)
		"rebote":
			for i in n:data[i]=.4*sin(TAU*(170.-500.*i/RATE)*i/RATE)*exp(-i/RATE*26.)
		"bici":
			for i in n:
				var t=i/RATE
				data[i]=.13*(sin(TAU*2350.*t)+.5*sin(TAU*3710.*t))*(exp(-fmod(t,.16)*17.) if t<.32 else exp(-(t-.16)*17.))
		"ladrido":
			var phase=0.
			for i in n:
				var t=fmod(i/RATE,.17)
				phase+=TAU*(520.-1500.*t)/RATE
				data[i]=.24*(sin(phase)+.5*sin(phase*2.)+rng.randf_range(-.3,.3))*exp(-t*22.)*minf(1.,t*200.)
		"pato":
			for i in n:
				var t=fmod(i/RATE,.15)
				data[i]=.16*(fmod(t*(330.-300.*t),1.)-.5)*2.*sin(TAU*1050.*t)*exp(-t*15.)*minf(1.,t*150.)
	var bytes=PackedByteArray()
	bytes.resize(n*2)
	for i in n:bytes.encode_s16(i*2,int(clampf(data[i],-.95,.95)*32000))
	var s=AudioStreamWAV.new()
	s.mix_rate=int(RATE)
	s.format=AudioStreamWAV.FORMAT_16_BITS
	s.data=bytes
	if k in ["murmullo","pajaros","ciudad"]:
		s.loop_mode=AudioStreamWAV.LOOP_FORWARD
		s.loop_end=n
	bank["c_"+k]=s
	return s
func ambiente(levels_now):
	metas=levels_now
	for k in metas:
		if metas[k]>0. and not fondos.has(k):
			var player=AudioStreamPlayer.new()
			add_child(player)
			player.stream=onda(k)
			player.volume_db=-60.
			fondos[k]=[player,0.]
func _process(dt):
	for k in fondos:
		var r=fondos[k]
		r[1]=move_toward(r[1],metas.get(k,0.),dt*.7)
		r[0].volume_db=fx.volume_db+linear_to_db(maxf(.0001,r[1]*.8))
		if r[1]>.01 and not r[0].playing:r[0].play()
		elif r[1]<=.01 and r[0].playing:r[0].stop()
func suelto(k,level):
	if voices.is_empty():note("xilo",.001);voices[0].stop()
	var player=voices[next_voice]
	next_voice=(next_voice+1)%voices.size()
	player.stream=onda(k)
	player.pitch_scale=randf_range(.88,1.16)
	player.volume_db=fx.volume_db+linear_to_db(maxf(.001,level))
	player.play()
