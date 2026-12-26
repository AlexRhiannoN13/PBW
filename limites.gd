extends RefCounted
const WEST=-32.4
const EAST=23.94
const NORTH=-3.1
const SOUTH=97.86
const GRID=Rect2i(-162,-16,283,508)
const SAVE_LIMIT=100
static func inside(p,m):
	return is_finite(p.x) and is_finite(p.z) and p.x>=WEST+m and p.x<=EAST-m and p.z>=NORTH+m and p.z<=SOUTH-m
