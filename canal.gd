extends Node2D
var recipe="Helado"
var t=0.
var channel=0
var rain=false
var night=false
var art
var score=0
var viewport
var mat
var audio
var volume=.5
var leds=true
var last=-1.
var beat=-1
var upstairs=false
var light
func install(g,second=false):
	upstairs=second
	viewport=SubViewport.new()
	viewport.disable_3d=true
	var panel=g.house.screen if upstairs else g.rooms.screen
	if upstairs:
		light=OmniLight3D.new()
		panel.add_child(light)
		light.position.z=.42
		light.omni_range=2.8
		light.light_energy=1.4
		light.hide()
	else:light=g.rooms.backlight
	panel.mesh=QuadMesh.new()
	panel.mesh.size=Vector2(2.94,1.67) if upstairs else Vector2(3.28,1.96)
	panel.scale=Vector3.ONE
	panel.position.z=.108
	viewport.size=Vector2i(480,288)
	viewport.render_target_update_mode=SubViewport.UPDATE_DISABLED
	g.add_child(viewport)
	viewport.add_child(self)
	art=g.studio.tex
	mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture=viewport.get_texture()
	audio=AudioStreamPlayer3D.new()
	panel.add_child(audio)
	audio.max_distance=9.
	audio.unit_size=2.
func tick(g):
	var d=g.vida.afternoon.d
	recipe=d.recipe if d.recipe!="" else (d.last if d.last!="" else "Helado")
	if not upstairs:
		channel=g.rooms.channel
	light.visible=leds and channel!=0
	audio.volume_db=linear_to_db(volume*g.fx*.29+.00001)
	var panel=g.house.screen if upstairs else g.rooms.screen
	if channel<2:
		if upstairs:panel.material_override=g.home.paint("373650")
		audio.stop()
		return
	panel.material_override=mat
	if g.mora.position.distance_to(panel.global_position)>12:return
	if g.time-last<.062:return
	last=g.time
	t=g.time
	score=g.count
	night=g.hour>19 or g.hour<6
	rain=g.rain
	light.light_color=Color.from_hsv(fmod(.07*t+.14*channel,1.),.61,1.)
	if int(t/3.)!=beat:
		beat=int(t/3.)
		if volume>0:
			audio.stream=g.sound.bank[["gato","lluvia","clic","madera","paso"][channel-2]]
			if channel!=3:audio.play()
	queue_redraw()
	viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
func dot(x,y,r,c):
	draw_circle(Vector2(x,y),r,Color(c))
func rect(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))
func caption(txt,x,y,size=24):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),txt,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("432252"))
func cat(x,y,s):
	draw_set_transform(Vector2(x,y),.08*sin(t*4),Vector2.ONE*s)
	draw_arc(Vector2(40,5),28,-1,1.5,17,Color("99451f"),12,true)
	dot(0,13,31,"fff8ee")
	for a in [-1,1]:
		dot(a*22,36,10,"fff0cf")
		dot(a*40,-24,14,"99451f")
		dot(a*42,-8,15,"99451f")
	dot(0,-22,40,"c96a30")
	for i in 4:dot(0,-52+i*11,7+i,"fff8ee")
	for a in [-1,1]:
		dot(a*16,-23,6,"40264b")
		dot(a*18,-25,2,"ffffff")
		dot(a*9,-7,10,"fff3e2")
	dot(0,-11,4,"723b57")
	draw_set_transform(Vector2.ZERO)
func _draw():
	rect(0,0,480,288,"89d6ed" if not night else "7972c0")
	dot(398,65,36,"ffed8c")
	for i in 5:
		var x=fmod(t*26+122*i,620)-70
		for j in 3:dot(x+18*j,66-11*(j%2),19,"fff5eb")
	rect(0,211,480,77,"97d3a5")
	match channel:
		2:
			var x=240+162*sin(t*1.15)
			dot(x+26*cos(t*2),189-87*abs(sin(t*2)),16,"f84d77")
			cat(x-27,172-42*maxf(0,sin(t*4-1)),1.08)
			caption("Luma y la pelotita",26,36)
		3:
			if rain:
				for i in 60:rect(fmod(i*71,480),fmod(122*t+61*i,280),3,10,"ceeeff")
			cat(94,195,1.2)
			rect(173,98,282,116,"fff0d4")
			caption("En nuestro jardín",193,136,22)
			caption("Llueve" if rain else ("Noche" if night else "Sol"),193,189,39)
		4:
			cat(237,153,1.39)
			rect(0,190,480,110,"f59c91")
			for i in 4:
				var u=fmod(t*.54+i*.25,1.)
				dot(55+385*u,188-115*sin(u*PI),16,["ffcf60","8ec563","a15867","ffefe1"][i])
			rect(285,178,154,53,"ffedd9")
			caption("Mini Chef   •   "+recipe,24,37)
		5:
			rect(40,16,400,256,"fff2dc")
			draw_texture_rect(art,Rect2(48,24,384,240),false)
			cat(40+400*fmod(t*.1,1.),257,.59)
		6:
			cat(100,179,1.25)
			rect(193,102,268,103,"ffebc6")
			caption("¡Noticias!",213,141,28)
			caption("%d mimos a Luma"%score,212,179,22)
			rect(0,221,480,67,"ffb4cc")
			caption("En vivo desde casa",480-fmod(t*95,770),265,28)
