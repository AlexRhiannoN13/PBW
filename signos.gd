extends RefCounted
const Arte=preload("res://arte.gd")
const Dibujos=preload("res://dibujos.gd")
const ICONS={
"Goma":'<path fill="#f39abc" d="M6 39L34 8L57 29L34 55H23Z"/><path fill="#a9d7fa" d="M19 25L34 8L57 29L42 46Z"/><path d="M24 55H56"/>',
"Grosor":'<path d="M10 12H54M10 30H54" stroke="#8850ad" stroke-width="5"/><path d="M14 49H50" stroke="#d85b80" stroke-width="14"/>',
"Flor":'<path fill="#ff85a9" d="M23 20C15 1 49 1 41 20C60 6 68 37 47 35C66 53 32 66 32 45C30 67 0 51 17 35C-4 37 5 7 23 20Z"/><circle cx="32" cy="31" r="9" fill="#ffd340"/>',
"Espejo":'<path fill="#85dce5" d="M24 9L5 49H24ZM40 9L59 49H40Z"/><path d="M32 6V57" stroke-dasharray="5 6"/>',
"Nueva":'<path fill="#fff" d="M10 5H41L54 18V58H10Z"/><path d="M40 5V19H54M20 37H44M32 25V49" stroke="#49ac95" stroke-width="5"/>',
"Deshacer":'<path fill="#ec89ac" d="M5 25L28 7V18Q61 17 55 54Q48 31 28 34V44Z"/>',
"Rehacer":'<path fill="#8dcdec" d="M59 25L36 7V18Q3 17 9 54Q16 31 36 34V44Z"/>',
"Galería":'<path fill="#fdb974" d="M6 9H46V44H6Z"/><path fill="#95ddf0" d="M15 18H58V55H15Z"/><path fill="#6cca89" d="M15 48L31 31L41 43L49 36L58 47V55H15Z"/><circle fill="#ffe66f" cx="47" cy="27" r="5"/>',
"Colgar":'<path d="M12 24L32 6L52 24"/><rect fill="#f2ad5b" x="5" y="22" width="54" height="35" rx="4"/><path fill="#fff9df" d="M12 29H52V50H12Z"/><path fill="#f789ab" d="M32 47Q12 31 32 35Q52 31 32 47Z"/>',
"Guardar":'<path fill="#ae97ef" d="M7 7H47L57 17V57H7Z"/><path fill="#fffbdf" d="M17 7H42V24H17ZM16 34H48V57H16Z"/><path d="M24 44H41"/>',
"Pijama":'<path fill="#9b92ef" d="M20 6L32 11L44 6L58 16L53 33L44 27V56H35L32 40L28 56H19V28L10 33L5 16Z"/><path d="M28 19H35M28 26H35M20 34H44" stroke="white"/>',
"Tutú":'<path fill="#ee8fba" d="M21 6L32 16L43 6V30L59 45Q53 57 32 54Q10 57 5 45L21 30Z"/><path d="M18 32H46M25 34L19 51M39 34L45 51" stroke="white"/>',
"Capa":'<path fill="#f66078" d="M20 9L32 15L44 9L59 54L32 47L5 54Z"/><circle fill="#ffda6a" cx="32" cy="19" r="6"/>',
"Jardinero":'<path fill="#79cbde" d="M16 6H24V22H40V6H48V56H35L32 39L28 56H16Z"/><path fill="#ffdb80" d="M23 27H41V36H23Z"/>',
"Sombrero":'<ellipse fill="#fbd179" cx="32" cy="42" rx="29" ry="10"/><path fill="#ffe595" d="M12 39Q14 8 32 10Q52 8 52 39Z"/><path stroke="#ee89a4" stroke-width="6" d="M16 31H48"/>',
"Malla":'<path fill="#66d7ca" d="M15 5H21Q32 30 43 5H49L44 24L49 42Q40 43 35 56H29Q25 44 15 42L20 24Z"/><path stroke="white" d="M21 28H43M20 35H44"/>',
"Deporte":'<path fill="#fd8976" d="M14 8H24L32 16L40 8H50V32H14Z"/><path fill="#7a81cc" d="M15 37H49L53 55H36L32 47L28 55H11Z"/>',
"Abrigo":'<path fill="#f8b34e" d="M18 7Q32 1 46 7L58 32L51 38L46 30V56H18V30L13 38L6 32Z"/><path d="M32 13V56M22 11L32 21L42 11"/>',
"Pollera":'<path fill="#bb8dee" d="M18 14H46L58 48Q32 57 6 48Z"/><path stroke="white" d="M16 23H48M26 24L22 47M38 24L42 47"/>',

"Charlar":'<path fill="#fff6d6" d="M7 29C7 2 57 2 57 29Q57 48 34 48L19 57L21 46Q7 43 7 29Z"/><path stroke-width="6" d="M20 29h1M31 29h1M42 29h1"/>',
"Jugar":'<circle fill="#fff" cx="32" cy="32" r="26"/><path fill="#7663ab" d="M32 20L44 29L39 42H25L20 29Z"/><path d="M32 20V7M44 29L57 24M39 42L47 52M25 42L17 52M20 29L7 24"/>',
"Bailar":'<path fill="#ff77a5" d="M19 42V15L53 6V42C53 54 34 55 34 44Q34 34 46 36V20L26 26V48C26 60 6 61 6 50Q6 40 19 42Z"/>',
"Acariciar":'<path fill="#ff759a" d="M32 55C-21 24 17 -5 32 20C47 -5 85 24 32 55Z"/><path stroke="white" d="M14 25Q14 19 19 19"/>',
"Saludar":'<path fill="#ffc18b" d="M17 47L6 32Q4 22 13 27L20 33L14 15Q14 7 21 11L27 26L25 8Q27 1 32 8L35 25L39 10Q45 5 46 13L43 29L50 20Q58 17 56 26L49 46Q35 64 17 47Z"/>',
"Carrito":'<path fill="#76ded6" d="M5 10H14L23 43H49L57 20H18Z"/><circle fill="#fff" cx="24" cy="52" r="5"/><circle fill="#fff" cx="47" cy="52" r="5"/><path d="M30 20L32 42M43 20L40 42M20 31H53"/>',
"Descansar":'<path fill="#ffe080" d="M43 7A26 26 0 1 0 58 41Q25 49 43 7Z"/><path d="M45 17H58L45 30H58"/>',
"TV":'<rect x="6" y="12" width="52" height="37" rx="7" fill="#84c5ff"/><path fill="#fff" d="M26 20L43 31L26 41Z"/><path d="M19 56H45"/>',
"Más":'<path stroke="#764898" stroke-width="12" d="M12 32h1M31 32h1M50 32h1"/>',

"Decorar":'<path fill="#ff98ab" d="M11 38V20Q11 10 21 10H43Q53 10 53 20V38Z"/><path fill="#ffd37c" d="M6 45V33Q6 23 17 30V38H47V30Q58 23 58 33V50H6Z"/><path d="M13 50V56M51 50V56"/>',
"Casa":'<path fill="#FF8898" d="M8 31L32 8L56 31V55H8Z"/><path d="M3 32L32 6L61 32"/><path fill="#ffedbd" d="M24 55V35H40V55Z"/>',
"Vista":'<rect x="6" y="17" width="52" height="36" rx="9" fill="#74d8da"/><circle cx="32" cy="35" r="12" fill="#fff"/><path d="M20 16L24 9H40L44 16"/>',
"Mora":'<path d="M36 12Q56 2 60 22Q62 38 52 46Q48 30 38 22Z" fill="#814639"/><circle cx="31" cy="33" r="23" fill="#864339"/><ellipse cx="31" cy="40" rx="20" ry="17" fill="#ffc59f"/><path d="M13 33Q24 34 34 20Q40 32 50 33Q48 16 31 14Q15 16 13 33Z" fill="#864339"/><path d="M23 40v3M39 40v3M28 48q3 4 6 0"/><circle cx="41" cy="14" r="5" fill="#ff8fc4"/>',
"Luma":'<circle cx="32" cy="32" r="22" fill="#d2763a"/><path d="M27 11h10L40 36H24Z" fill="#fffaf2" stroke="none"/><path d="M14 16Q2 18 4 38Q6 50 14 46Q18 34 18 22Z" fill="#99451f"/><path d="M50 16Q62 18 60 38Q58 50 50 46Q46 34 46 22Z" fill="#99451f"/><ellipse cx="32" cy="43" rx="14" ry="10" fill="#fffaf2"/><path d="M22 29v4M42 29v4M27 45q5 5 10 0"/><circle cx="32" cy="39" r="3" fill="#3a2433"/>',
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
	var official=Arte.objeto(k)
	if official:return official
	var art=Dibujos.ICONS.get(k,ICONS.get(k,""))
	if art=="":return null
	if not cache.has(k):
		var i=Image.new()
		var svg='<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64"><g fill="none" stroke="#502f54" stroke-linejoin="round" stroke-linecap="round" stroke-width="3.6">'+art+'</g></svg>'
		if i.load_svg_from_string(svg,3.)!=OK:return null
		cache[k]=ImageTexture.create_from_image(i)
	return cache[k]
