extends Control
var finger=-1
var value=Vector2.ZERO
var left=true
var mult=1.
func layout():
	var room=get_parent().size
	size=Vector2(182,182)*mult*(1.35 if room.y>room.x else 1.)
	position=Vector2(48 if left else get_parent().size.x-size.x-48,get_parent().size.y-size.y-47)
	queue_redraw()
func _draw():
	var c=size*.5
	var r=c.x
	draw_circle(c,r,Color("4b335a60"))
	draw_arc(c,r-3,0,TAU,48,Color("fff4decc"),5,true)
	for i in 4:
		var a=Vector2.RIGHT.rotated(i*PI/2)
		draw_circle(c+a*r*.78,4,Color("fff5ddcc"))
	var p=c+value*r*.59
	draw_circle(p+Vector2(0,4),r*.41,Color("52355788"))
	draw_circle(p,r*.41,Color("fff0d4"))
	draw_circle(p,r*.33,Color("f195a8"))
	draw_circle(p+Vector2(-7,-8),r*.10,Color("ffcad6"))
func reset():
	finger=-1
	value=Vector2.ZERO
	queue_redraw()
func handle(e):
	var mouse=e is InputEventMouseButton or e is InputEventMouseMotion
	var drag=e is InputEventScreenDrag or e is InputEventMouseMotion
	if not mouse and not (e is InputEventScreenTouch or e is InputEventScreenDrag):return false
	var id=999 if mouse else e.index
	if not drag and e.pressed and finger<0 and get_global_rect().has_point(e.position):finger=id
	if id!=finger:return false
	if not drag and not e.pressed:reset()
	else:
		value=((e.position-global_position-size*.5)/(size.x*.31)).limit_length(1.)
		if value.length()<.12:value=Vector2.ZERO
		queue_redraw()
	return true
