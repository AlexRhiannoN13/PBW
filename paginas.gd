extends "res://pelicula.gd"
# Dibujos de los cuentos: 160 x 77.
var book=0
var page=0
var choice=0
var done=0.
var poke=0.
func sky(c="bfeaff",ground="8fd07a"):
	rect(0,0,160,77,c)
	for i in 4:dot(fmod(i*47.+t*2.,190)-15,12+i%2*8,7,"ffffff",.6)
	rect(0,60,160,17,ground)
func dragon(x,y,s,scarf=false):
	for i in 4:tri(Vector2(x-(12+i*4)*s,y+(6-i)*s),Vector2(x-(18+i*5)*s,y+(10-i*2)*s),Vector2(x-(10+i*4)*s,y+12*s),"7fd6a0")
	dot(x,y+10*s,14*s,"7fd6a0",.85)
	dot(x+2*s,y+12*s,9*s,"fff0b8",.85)
	for e in [-1,1]:tri(Vector2(x-6*s,y+3*s),Vector2(x-(18+e*3)*s,y-8*s),Vector2(x-16*s,y+7*s),"ffb0c8")
	dot(x+7*s,y-7*s,10*s,"7fd6a0")
	dot(x+15*s,y-4*s,6*s,"9be3b4",.8)
	for i in 3:tri(Vector2(x+(1+i*4)*s,y-15*s),Vector2(x+(5+i*4)*s,y-15*s),Vector2(x+(3+i*4)*s,y-21*s),"ff9d6b")
	dot(x+9*s,y-9*s,3*s,"ffffff")
	dot(x+10*s,y-9*s,1.6*s,"3a2433")
	dot(x+18*s,y-5*s,1*s,"3a2433")
	dot(x+7*s,y-3*s,2*s,"ff9fae")
	if scarf:
		dot(x+4*s,y+2*s,9*s,"ff6f86",.36)
		rect(x-4*s,y+2*s,5*s,12*s,"ff6f86")
func bow(x,y,s):
	for e in [-1,1]:tri(Vector2(x,y),Vector2(x+e*9*s,y-6*s),Vector2(x+e*9*s,y+6*s),"ff5f86")
	dot(x,y,2.8*s,"ffb0c8")
func flower(x,y,s,c):
	for i in 6:
		var p=Vector2(x,y)+Vector2.from_angle(i*TAU/6.+.1*sin(t))*7*s
		dot(p.x,p.y,5*s,c)
	dot(x,y,5*s,"ffd257")
	for e in [-1,1]:dot(x+e*1.8*s,y-.6*s,.7*s,"3a2433")
func plate(i,name_now):
	rect(10+i*75,28,65,48,"ffffff")
	rect(12+i*75,30,61,44,["ffe3ee","dff1ff"][i])
	draw_string(get_theme_default_font(),Vector2(10+i*75,72)*unit,name_now,HORIZONTAL_ALIGNMENT_CENTER,65*unit,int(7*unit),Color("6a3f8c"))
func _draw():
	match book*10+page:
		0:
			sky()
			rect(112,24,30,38,"d9c0ff");rect(108,14,10,48,"c9a9ec");rect(136,14,10,48,"c9a9ec")
			for x in [113,141]:tri(Vector2(x-7,14),Vector2(x+7,14),Vector2(x,2),"ff8fb7")
			dragon(48,40+2*poke,1.)
			for i in int(6*poke+2*done):dot(74+i*5,36+2*sin(t*20.+i),2+i*.7,["ffd257","ff8f45"][i%2])
		1:
			sky()
			dragon(80,14,.5)
			plate(0,"Sopa");plate(1,"Bufanda")
			rect(30,48,26,10,"7fc4ff");dot(43,48,13,"ffcf8f",.3)
			for i in 3:dot(36+i*7+sin(t*3.+i),41-i%2*3,1.6,"ffffff")
			dot(117,47,14,"ff6f86",.42);dot(117,47,8,"dff1ff",.36);rect(122,48,7,13,"ff6f86")
		2:
			sky("ffe9c8","e9b98a")
			dragon(80,38+poke,1.2,choice==1)
			if choice==0:
				rect(112,50,24,10,"7fc4ff");dot(124,50,12,"ffcf8f",.3)
			for i in int(1+done*4):
				var y=20-fmod(t*6.+i*7.,18.)
				for e in [-1,1]:dot(50+i*17+e*1.6,y,2,"ff7f96")
				tri(Vector2(46.6+i*17,y+.8),Vector2(53.4+i*17,y+.8),Vector2(50+i*17,y+5),"ff7f96")
		3:
			sky()
			dragon(38,40-3*poke,1.,choice==1)
			for i in 12:
				var u=fmod(t*.25+i*.083,1.)
				var x=62+u*100
				var y=38-24*u+9*sin(i*2.+t)
				dot(x,y,3+i%3*1.6,Color(1,1,1,.55))
				dot(x-1,y-1,1,"ffffff")
		10:
			sky()
			var x=20+done*100
			var y=34+8*sin(t*2.)
			for i in 4:draw_line(Vector2(x-34-i*4,y-8+i*6)*unit,Vector2(x-12,y-8+i*6)*unit,Color(1,1,1,.8),1.4*unit,true)
			dot(x,y,6,"c98354",1.3)
			for e in [-1,1]:dot(x+e*2,y,.9,"3a2433")
			for i in 5:draw_line(Vector2(x,y-7)*unit,Vector2(x-8+i*4,y-17)*unit,Color("ffffff"),.8*unit,true)
		11:
			sky()
			plate(0,"Jardín");plate(1,"Luna")
			rect(14,54,57,8,"8fd07a");flower(42,46,.9,"ff9fbe")
			dot(117,48,14,"ffe27a");dot(112,45,3,"f0c44e");dot(121,52,2,"f0c44e")
		12:
			if choice==0:sky()
			else:
				space(1.);dot(80,112,56,"ffe27a")
			var h=8+done*16
			draw_line(Vector2(80,62)*unit,Vector2(80,62-h)*unit,Color("5aa56a"),2.4*unit,true)
			for e in [-1,1]:dot(80+e*5,62-h*.6,4,"8fd07a",.6)
			for i in 7:dot(68+i*4,fmod(t*40.+i*11.,34)+8*(1.-poke),1.3,"5fbdf5")
			dot(80,8,14,"ffffff",.5)
		13:
			if choice==0:sky()
			else:
				space(1.);dot(80,112,56,"ffe27a")
			draw_line(Vector2(80,64)*unit,Vector2(80,30)*unit,Color("5aa56a"),4*unit,true)
			for i in 4:dot(80+(9 if i%2 else -9),58-i*7,6,"8fd07a",.55)
			flower(80,24,1.7+.2*poke,"ff9fbe" if choice==0 else "b39cf5")
			mora(36,38,.9,.6+.4*sin(t*5.))
			luma(124,46,.8)
		20:
			sky()
			luma(38+3*sin(t*2.),42,1.1,false)
			for i in 6:dot(96+(i%3)*14,46-floori(i/3.)*12+2*poke*sin(t*30.),12,["6fbf72","8fd07a"][i%2])
			if done>.4:dot(110,40,2,"3a2433");dot(116,40,2,"3a2433")
		21:
			sky()
			plate(0,"Cama");plate(1,"Pileta")
			rect(20,48,46,12,"ff9fbe");rect(20,42,14,8,"ffffff");rect(34,46,32,14,"b39cf5")
			rect(92,46,50,14,"6fd3f0");for i in 3:dot(100+i*16,50+sin(t*3.+i),4,"bfeefb",.3)
		22:
			if choice==0:
				rect(0,0,160,77,"ffe3ee");rect(0,62,160,15,"e9b98a")
				rect(66,38,84,24,"ff9fbe");rect(68,28,26,14,"ffffff");rect(92,34,58,28,"b39cf5")
			else:
				sky();rect(60,48,96,24,"6fd3f0")
				for i in 5:dot(70+i*18,52+sin(t*3.+i),5,"bfeefb",.3)
			luma(34,42,1.1)
			bow(108,(32 if choice==0 else 48)-done*10-3*poke,.7+done*.4)
		23:
			sky("ffe9c8","ffcf9f")
			luma(80,44-5*absf(sin(t*4.)),1.5)
			bow(80,24-5*absf(sin(t*4.)),1.)
			for i in 26:rect(fmod(i*29.,160),fmod(t*20.+i*13.,77),1.6,2.4,["ff8fb7","ffd257","8fd3b6","b39cf5"][i%4])
