extends RefCounted
const ICONS={
"Decorar":'<path fill="#ff98ab" d="M11 38V20Q11 10 21 10H43Q53 10 53 20V38Z"/><path fill="#ffd37c" d="M6 45V33Q6 23 17 30V38H47V30Q58 23 58 33V50H6Z"/><path d="M13 50V56M51 50V56"/>',
"Casa":'<path fill="#FF8898" d="M8 31L32 8L56 31V55H8Z"/><path d="M3 32L32 6L61 32"/><path fill="#ffedbd" d="M24 55V35H40V55Z"/>',
"Vista":'<rect x="6" y="17" width="52" height="36" rx="9" fill="#74d8da"/><circle cx="32" cy="35" r="12" fill="#fff"/><path d="M20 16L24 9H40L44 16"/>',
"Mora":'<circle cx="15" cy="18" r="11" fill="#814639"/><circle cx="49" cy="18" r="11" fill="#814639"/><circle cx="32" cy="32" r="24" fill="#864339"/><ellipse cx="32" cy="39" rx="21" ry="18" fill="#ffc59f"/><path d="M24 36v3M40 36v3M29 44q3 4 6 0"/><circle cx="47" cy="20" r="6" fill="#ffdd79"/>',
"Luma":'<path fill="#ffb561" d="M8 28L8 9L24 19Q32 17 40 19L56 9V28C71 68 -7 68 8 28Z"/><ellipse cx="32" cy="43" rx="14" ry="9" fill="#fff4db"/><path d="M21 32v3M43 32v3M29 40l3 3 3-3"/>',
"Manos":'<path d="M23 16Q24 1 32 6Q41 5 41 16"/><rect x="11" y="13" width="42" height="44" rx="14" fill="#f18daf"/><rect x="17" y="33" width="30" height="18" rx="6" fill="#ffca6e"/><path d="M26 23h12"/>',
"Pintar":'<path fill="#ffba63" d="M18 38L46 7Q56 1 58 13L29 47Z"/><path fill="#ea7cac" d="M29 47Q29 59 4 58Q10 53 11 44Q13 35 20 38Z"/>',
"Clima":'<circle cx="25" cy="24" r="16" fill="#ffd360"/><path fill="#bde9ff" d="M16 53C0 52 4 33 17 34Q29 13 43 31C63 26 67 54 48 53Z"/>',
"Mapa":'<path fill="#b4e3bf" d="M5 17L23 9L42 17L59 9V49L42 56L23 48L5 56Z"/><path fill="#ff868c" d="M32 44Q8 18 32 11Q56 18 32 44Z"/><circle cx="32" cy="23" r="4" fill="white"/>',
"Ropa":'<path fill="#ffa6ca" d="M22 10Q31 24 42 10L58 20L51 33L44 30V55H20V30L13 33L6 20Z"/>',
"Luz":'<circle cx="32" cy="27" r="20" fill="#ffdc64"/><path d="M25 49h14M28 56h8"/>',
"Alfombra":'<ellipse fill="#d698ec" cx="32" cy="32" rx="28" ry="18"/><ellipse fill="#ffcee2" cx="32" cy="32" rx="17" ry="10"/>',
"Listo":'<path stroke="#238b60" stroke-width="9" d="M8 33L25 50L54 14"/>',
"Cancelar":'<path stroke="#cb5578" stroke-width="8" d="M14 14L50 50M50 14L14 50"/>'
}
var cache={}
func get_icon(k):
	if not ICONS.has(k):return null
	if not cache.has(k):
		var i=Image.new()
		var svg='<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64"><g fill="none" stroke="#502f54" stroke-linejoin="round" stroke-linecap="round" stroke-width="3.6">'+ICONS[k]+'</g></svg>'
		if i.load_svg_from_string(svg,1.5)!=OK:return null
		cache[k]=ImageTexture.create_from_image(i)
	return cache[k]
