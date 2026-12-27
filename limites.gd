extends RefCounted
const WEST=-32.4
const EAST=29.94
const NORTH=-12.72
const SOUTH=97.86
const GRID=Rect2i(-162,-64,313,556)
const SAVE_LIMIT=100
static func inside(p,m):
	return is_finite(p.x) and is_finite(p.z) and p.x>=WEST+m and p.x<=(23.94 if p.z>13.4 else EAST)-m and p.z>=NORTH+m and p.z<=SOUTH-m
