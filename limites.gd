extends RefCounted
# El oeste llega más lejos en el parque; la casa y las calles del sur terminan antes.
const WEST=-62.4
const HOME_WEST=-32.4
const PARK=Vector2(13.4,120.)
const EAST=29.94
const NORTH=-12.72
const SOUTH=106.26
const GRID=Rect2i(-312,-64,463,598)
const SAVE_LIMIT=110
static func inside(p,m):
	return is_finite(p.x) and is_finite(p.z) and p.x>=(WEST if p.z>PARK.x and p.z<PARK.y else HOME_WEST)+m and p.x<=EAST-m and p.z>=NORTH+m and p.z<=SOUTH-m
