extends Control
# Muestra qué se está cocinando y cuánto falta. Al tocarlo se sigue con el paso siguiente.
var g
func setup(game):
	g=game
	size=Vector2(132,132)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	var b=Button.new()
	add_child(b)
	b.size=size
	b.flat=true
	b.focus_mode=Control.FOCUS_NONE
	for mode in ["normal","hover","pressed","focus"]:b.add_theme_stylebox_override(mode,StyleBoxEmpty.new())
	b.pressed.connect(touch)
func wanted():return g.vida.afternoon.d.recipe!="" and g.house.practice<=0 and g.busy!="Preparar pizza"
func touch():
	if g.vida.afternoon.d.wait>0 and not g.house.stove.paused(g.vida.afternoon.d):g.vida.afternoon.detail(g.vida.afternoon.d.recipe)
	else:g.house.prepare()
func _draw():
	var d=g.vida.afternoon.d
	if d.recipe=="":return
	var c=size*.5
	var total=1.
	if d.stage>0:total=maxf(1.,float(g.vida.afternoon.TIMES.get(g.vida.afternoon.RECIPES[d.recipe][1][d.stage-1],1)))
	var ready=d.wait<=0
	var beat=1.+(.05*sin(g.time*6.) if ready else 0.)
	draw_set_transform(c,0.,Vector2.ONE*beat)
	draw_circle(Vector2(0,5),60,Color("3a1f5c55"),true,-1.,true)
	draw_circle(Vector2.ZERO,60,Color.WHITE,true,-1.,true)
	draw_circle(Vector2.ZERO,53,Color("bff2d4" if ready else "ffeccb"),true,-1.,true)
	draw_arc(Vector2.ZERO,54,-PI*.5,-PI*.5+TAU*(1. if ready else 1.-d.wait/total),64,Color("3fbf83" if d.over<8. else "ff6b5e") if ready else Color("ff9b52"),10,true)
	var tex=g.vida.icon(d.recipe)
	if tex:draw_texture_rect(tex,Rect2(-34,-34,68,68),false)
	if ready:draw_texture_rect(g.signs.get_icon("Dedo"),Rect2(14,12+5*sin(g.time*6.),46,46),false)
