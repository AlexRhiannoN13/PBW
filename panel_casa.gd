extends Control
var kind=""
func rect(x,y,w,h,r,c):
	var s=StyleBoxFlat.new()
	s.bg_color=Color(c)
	s.set_corner_radius_all(r)
	draw_style_box(s,Rect2(x,y,w,h))
func dot(x,y,r,c):draw_circle(Vector2(x,y),r,Color(c))
func _draw():
	match kind:
		"bolso":
			draw_arc(Vector2(472,20),65,PI,TAU,32,Color("863f48"),24,true)
			draw_arc(Vector2(472,20),65,PI,TAU,32,Color("ffb274"),12,true)
			for x in [-36,872]:
				rect(x,238,108,215,43,"8a4650")
				rect(x,247,108,192,40,"e47962")
				rect(x,270,108,18,8,"ffcc7b")
			rect(0,0,944,584,83,"803c50")
			rect(7,6,930,563,79,"e5755e")
			rect(21,86,902,383,55,"9c4552")
			rect(30,97,884,356,48,"623747")
			for x in [42,481]:
				rect(x,185,421,245,39,"bf5c54")
				rect(x,204,421,221,34,"e59068")
				for j in 23:rect(x+14+j*17,402,10,4,2,"ffe5b9")
			for i in 42:rect(55+i*20,466,12,8,2,"ffd6a1")
			rect(775,463,31,41,10,"ffbf4d")
			dot(790,492,6,"9d444f")
			for x in [100,844]:
				dot(x,51,26,"ffb473")
				dot(x,51,15,"fff0be")
		"frio":
			rect(0,0,944,584,54,"336974")
			rect(5,5,934,567,50,"77c7bd")
			rect(24,81,896,397,32,"e3ffff")
			rect(37,94,870,371,26,"acd8df")
			rect(37,292,870,173,24,"71a9bf")
			for y in [184,277]:
				rect(32,y,880,15,6,"639caf")
				rect(29,y-4,886,11,5,"fffdfa")
			for x in [46,479]:
				rect(x,377,419,91,16,"c4eeee")
				rect(x+141,377,137,12,6,"548e9e")
			for x in [85,858]:
				for j in 3:draw_line(Vector2(x,49)+Vector2.from_angle(j*PI/3)*22,Vector2(x,49)-Vector2.from_angle(j*PI/3)*22,Color("efffff"),5,true)
		"chef":
			rect(0,0,944,584,44,"994c43")
			rect(6,4,932,565,41,"fff1ce")
			for j in 2:
				for i in 29:rect(12+i*32,94+j*378,32,16,0,"ed886b" if i%2 else "ffc5a0")
			rect(20,13,904,73,33,"bb5346")
			for x in [85,859]:
				for a in [-1,0,1]:dot(x+a*13,42-8*(1-abs(a)),13,"fff8eb")
				rect(x-17,44,34,22,5,"fff8eb")
			for j in 9:dot(471,129+j*39,5,"dfb893")
