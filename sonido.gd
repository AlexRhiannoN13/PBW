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
	for p in [music,fx,weather]:p.stop()

func setup():
	for p in [music,fx,weather]:add_child(p)
	music.stream=load("res://luna.ogg")
	music.stream.loop=true
	music.play()
	for k in ["campana","hornalla","lavadora","licuadora","microondas","paso","pasto","gato","clic","lluvia","madera","comer","timbre","tecla","agua"]:
		var samples=22050 if k in ["lluvia","microondas","campana","hornalla","lavadora","licuadora"] else (8200 if k in ["gato","timbre"] else 2700)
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
				"tecla":a=(.11*noise+.12*sin(.39*i))*exp(-x*13)
				"agua":a=low*.35+.14*sin(.12*i+x*x*180.)
				"clic":a=.27*sin(.24*i)
				"timbre":a=.26*sin(.22*i)+.11*sin(.444*i)
				"madera":a=.35*sin(.068*i)+low*.25
				"lluvia":a=.19*low+.046*noise
			if k not in ["lluvia","microondas","campana","hornalla","lavadora","licuadora"]:a*=sin(PI*x) if k=="gato" else (1-x)**3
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
