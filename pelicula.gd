extends Control
# Los cortos del cine, dibujados cuadro a cuadro. Pantalla de 160 x 82.
var g
var film=0
var t=0.
var unit=1.
func dot(x,y,r,c,s=1.):
	draw_set_transform(Vector2(x,y)*unit,0.,Vector2(1,s))
	draw_circle(Vector2.ZERO,r*unit,Color(c),true,-1.,true)
	draw_set_transform(Vector2.ZERO)
func rect(x,y,w,h,c):draw_rect(Rect2(Vector2(x,y)*unit,Vector2(w,h)*unit),Color(c))
func tri(a,b,c,col):draw_colored_polygon(PackedVector2Array([a*unit,b*unit,c*unit]),Color(col))
func star(x,y,r,c):
	var pts=PackedVector2Array()
	for i in 10:pts.append((Vector2(x,y)+Vector2.from_angle(i*PI/5.-PI/2)*(r if i%2==0 else r*.48))*unit)
	draw_colored_polygon(pts,Color(c))
func words(txt,y,s,c="ffffff"):
	draw_string(get_theme_default_font(),Vector2(0,y*unit),txt,HORIZONTAL_ALIGNMENT_CENTER,160*unit,int(s*unit),Color(c))
func luma(x,y,s,happy=true):
	dot(x,y+9*s,7*s,"fff8ee")
	dot(x,y,9*s,"c96a30")
	for i in 4:dot(x,y+(-7.+i*2.4)*s,1.7*s,"fff8ee")
	for e in [-1,1]:for i in 3:dot(x+e*(8.6+.4*i)*s,y+(-2.6+i*2.8)*s,3.1*s,"99451f")
	for e in [-1,1]:
		dot(x+e*3.6*s,y-s,1.4*s,"40264b")
		dot(x+e*2*s,y+3*s,2.6*s,"fff3e2")
	dot(x,y+1.6*s,1.1*s,"723b57")
	if happy:draw_arc(Vector2(x,y+3*s)*unit,2.4*s*unit,.3,PI-.3,12,Color("723b57"),.7*s*unit,true)
func mora(x,y,s,arms=0.):
	var hair=g.vida.hair_color()
	for q in [[6.,-10.,4.],[10.,-7.,4.],[11.5,-2.,3.4]]:dot(x+q[0]*s,y+q[1]*s,q[2]*s,hair)
	dot(x+4.6*s,y-10*s,1.8*s,"ff7fb8")
	tri(Vector2(x,y+5*s),Vector2(x-8*s,y+21*s),Vector2(x+8*s,y+21*s),"9a55e0")
	for e in [-1,1]:draw_line(Vector2(x+e*4*s,y+11*s)*unit,Vector2(x+e*11*s,y+(12-10*arms)*s)*unit,g.vida.skin_color(),3*s*unit,true)
	dot(x,y-s,9.6*s,hair)
	dot(x,y+s,8.2*s,g.vida.skin_color())
	for i in 4:dot(x-4.5*s+i*3*s,y-5*s,2.8*s,hair)
	for e in [-1,1]:
		dot(x+e*3.2*s,y+s,1.2*s,"3a2433")
		dot(x+e*5*s,y+3.6*s,1.4*s,"ff8f9f")
	draw_arc(Vector2(x,y+3*s)*unit,2.2*s*unit,.3,PI-.3,12,Color("3a2433"),.7*s*unit,true)
func fish(x,y,s,c,way=1.):
	tri(Vector2(x-way*6*s,y),Vector2(x-way*12*s,y-5*s),Vector2(x-way*12*s,y+5*s),c)
	dot(x,y,8*s,c,.72)
	dot(x+way*4*s,y-1.5*s,2*s,"ffffff")
	dot(x+way*4.6*s,y-1.5*s,1.1*s,"2a2350")
	dot(x-way*s,y+s,2.4*s,Color(1,1,1,.35))
func space(k):
	rect(0,0,160,82,"1d1a4a")
	for i in 46:dot(fmod(i*37.+t*k*(1+i%3),160),fmod(i*23.,82),.35+.25*(i%3),"ffffff")
func sea():
	for i in 9:rect(0,i*9.2,160,9.4,Color("7fe0f0").lerp(Color("2a5fa8"),i/8.))
	for i in 7:
		draw_colored_polygon(PackedVector2Array([Vector2(20*i+6*sin(t+i),0)*unit,Vector2(20*i+9+6*sin(t+i),0)*unit,Vector2(20*i-6,82)*unit,Vector2(20*i-26,82)*unit]),Color(1,1,1,.06))
	rect(0,72,160,10,"f3d9a0")
	for i in 9:
		for j in 5:dot(8+i*18+1.6*sin(t*2.+j*.7+i),72-j*3.6,2.1,["5fc48a","ff8fb7","b39cf5"][i%3])
	for i in 14:dot(fmod(i*31.,160),82-fmod(t*9.+i*17.,90),.8+.4*(i%3),Color(1,1,1,.6))
func _draw():
	var u=fmod(t,9.)/9.
	var part=int(t/9.)
	match film:
		0:
			match part:
				0:
					rect(0,0,160,82,"8fd8f7")
					for i in 5:dot(fmod(i*40.+t*3.,190)-15,16+i%2*9,8,"ffffff",.6)
					rect(0,68,160,14,"8fd07a")
					var y=52.-90.*pow(maxf(0.,u-.35)/.65,2.)
					if u>.3:
						for i in 6:dot(80+3*sin(i*3.+t*20.),y+19+i*4,5.-i*.5,["ffd257","ff8f45","ffffff"][i%3])
					tri(Vector2(70,y+4),Vector2(62,y+18),Vector2(70,y+16),"ff6f86")
					tri(Vector2(90,y+4),Vector2(98,y+18),Vector2(90,y+16),"ff6f86")
					rect(70,y-10,20,27,"fff6e2")
					tri(Vector2(70,y-10),Vector2(90,y-10),Vector2(80,y-24),"ff6f86")
					dot(80,y,8,"9fdcff")
					luma(80,y,.62)
					if u<.33:words(str(3-int(u/.11)),24,16,"ff6f86")
				1:
					space(12.)
					dot(170-200*u,24,13,"ff9f6b")
					dot(170-200*u,24,20,Color("ffe0a0"),.18)
					dot(240-230*u,60,9,"8fe0c4")
					dot(200-110*u,14,5,"d9b3ff")
					var y=44+6*sin(t*2.)
					for i in 5:dot(46-i*5,y+sin(t*18.+i),3.6-i*.5,["ffd257","ff8f45"][i%2])
					dot(64,y,15,"fff6e2",.6)
					tri(Vector2(76,y-6),Vector2(76,y+6),Vector2(88,y),"ff6f86")
					dot(64,y,7.4,"9fdcff")
					luma(64,y,.55)
				2:
					space(1.)
					dot(80,122,72,"ffe27a")
					for p in [[52,64,5],[80,72,7],[112,66,4],[98,58,3]]:dot(p[0],p[1],p[2],"f0c44e",.6)
					var hop=absf(sin(t*3.))
					luma(54,42-8*hop,1.)
					var x=lerpf(170.,106.,minf(1.,u*2.))
					var hey=absf(sin(t*3.+1.5))*5.
					dot(x,48-hey,9,"8fe07a")
					for e in [-1,1]:
						dot(x+e*4,33-hey,2,"8fe07a")
						dot(x+e*3.4,46-hey,2.3,"ffffff")
						dot(x+e*3.4,46-hey,1.2,"2a2350")
					if u>.5:
						for i in 3:star(80+12*cos(t*2.+i*2.1),30+6*sin(t*2.+i*2.1),3,"ffffff")
				_:
					rect(0,0,160,82,"3a3a80")
					for i in 30:dot(fmod(i*37.,160),fmod(i*19.,50),.6,"ffffff")
					rect(0,64,160,18,"4c8a6a")
					luma(66,50,1.1)
					mora(98,42,1.,.8)
					star(82,30+2*sin(t*3.),7+sin(t*4.),"ffd257")
					if u>.5:words("Fin",16,11,"ffe27a")
		1:
			sea()
			match part:
				0:
					fish(20+110*u,42+7*sin(t*3.),1.,"ff9d4d")
					if u>.5:words("¿Mamá?",18,9)
				1:
					var x=170-90*minf(1.,u*1.6)
					dot(x,40,34,"6f86d8",.68)
					dot(x+4,50,26,"c4d0ff",.5)
					dot(x-20,34,2.6,"ffffff")
					dot(x-20.4,34,1.5,"2a2350")
					draw_arc(Vector2(x-24,41)*unit,6*unit,.2,1.6,12,Color("2a2350"),1.*unit,true)
					for i in 4:dot(x+8+sin(t*3.+i)*2,16-i*3,2.4,"dff6ff")
					fish(30+6*sin(t*2.),48+4*sin(t*3.),.85,"ff9d4d")
				2:
					rect(96,54,34,18,"b8743f")
					rect(96,54-10*minf(1.,u*2.),34,8,"d38c4e")
					if u>.4:
						for i in 9:dot(100+i*3.3,53-(i%3)*2.4,2.6,["ffd257","ff8fb7","8fe0ff"][i%3])
						for i in 4:star(113+20*cos(t+i*1.6),36+9*sin(t+i*1.6),2.6,"ffe9a8")
					fish(56+6*sin(t*2.),44+4*sin(t*3.),.95,"ff9d4d")
				_:
					fish(66+3*sin(t*2.),44,.9,"ff9d4d")
					fish(98-3*sin(t*2.),40,1.5,"ff7f5c",-1.)
					for i in 4:fish(50+i*20,64+2*sin(t*4.+i),.45,["ffd257","ffb0c8"][i%2],-1. if i>1 else 1.)
					for i in 3:
						var y=30-fmod(t*8.+i*9.,28.)
						for e in [-1,1]:dot(81+i*4+e*1.6,y,2,"ff7f96")
						tri(Vector2(77.6+i*4,y+.8),Vector2(84.4+i*4,y+.8),Vector2(81+i*4,y+5),"ff7f96")
					if u>.5:words("Fin",16,11)
		2:
			rect(0,0,160,82,"ffe3c4" if part==0 else "9fdcff")
			if part>0:
				for i in 4:dot(fmod(i*50.+t*2.,190)-15,14+i%2*8,8,"ffffff",.6)
			rect(0,66,160,16,"e9b98a" if part==0 else "8fd07a")
			var big=[lerpf(.4,.8,u),lerpf(.8,2.2,u),2.2,2.2-1.3*u][mini(part,3)]
			if part>0:
				for i in 5:
					var x=12+i*34
					rect(x-9,50,18,18,["ff9f8f","ffd98a","b8dcff","d9c0ff","a9e4c4"][i])
					tri(Vector2(x-12,50),Vector2(x+12,50),Vector2(x,39),"d8647a")
			for i in 3:
				var w=(34-i*8)*big
				rect(80-w*.5,66-(i+1)*9*big,w,9*big,["ffd9a0","fff2dc","ffd9a0"][i])
				for j in 6:dot(80-w*.5+(j+.5)*w/6.,66-(i+1)*9*big+big,2.8*big,"ff9fbe")
			for j in 3:dot(80+(j-1)*5*big,66-27*big-2*big,2.4*big,"ef385a")
			match part:
				0:mora(34,42,1.1,.5+.5*sin(t*6.));luma(124,54,.9)
				1:
					mora(26,48,.8,1.)
					words("¡Crece!",12,10,"ff6f86")
				2:
					for i in 6:
						var x=[14,34,52,108,128,148][i]
						dot(x,54-3*absf(sin(t*5.+i)),4.6,["e7a170","bb714d","ffcf98","8c513b"][i%4])
						dot(x,63-3*absf(sin(t*5.+i)),5,["ff8fb7","8fd3b6","ffd257","9fb8ff"][i%4])
				_:
					mora(40,44,1.,1.);luma(122,52,1.)
					for i in 24:rect(fmod(i*29.,160),fmod(t*20.+i*13.,82),1.6,2.4,["ff8fb7","ffd257","8fd3b6","b39cf5"][i%4])
					if u>.5:words("Fin",16,11,"ff6f86")
		_:
			rect(0,0,160,82,"fff0dc")
			for i in 18:dot(fmod(i*43.,160),fmod(i*31.+t*5.,90),1.4,["ffc0d4","c9e8ff","ffe39a"][i%3])
			var z=1.+.08*sin(t*.5)
			var box=Vector2(100,62)*z
			rect(80-box.x*.5-2,40-box.y*.5-2,box.x+4,box.y+4,"c98354")
			draw_texture_rect(g.studio.tex,Rect2((Vector2(80,40)-box*.5)*unit,box*unit),false)
			luma(18+4*sin(t),66,.8)
			if part==0:words("Por Mora",12,9,"ff6f86")
	# Telón de entrada y de salida.
	var shut=clampf(1.-t/1.4,0.,1.)
	for s in [0,1]:rect(0 if s==0 else 160-82*shut,0,82*shut,82,"e8506a")
