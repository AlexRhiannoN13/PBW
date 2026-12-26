# Una tarde en el barrio
Base local del kit en mora-06, referencia remota 363ad31 confirmada. Sin checkout previo, conversaciones ni partidas reales adjuntas. Pruebas de base 4.7.2 en perfil temporal con PBW OK, guardado 0 y 1, MUNDO OK, CIUDAD OK y cuatro perfiles. El editor aislado informó errores de socket y configuración. Capturas de referencia excluidas.

Hito 1. limites, amiga, taller, barrio, ciudad, visibilidad, muebles. Reproducción del bloqueo en dos de seis tomas de giro.gd y seis despejadas después. La corrección usa capas instantáneas.
Hito 2. tarde, vida, juegos, canal. Recorrido completo de nueve góndolas con pago explícito. Se detectó conteo repetido al rebotar la pelota tras el gol. Corregido al limitar el cruce a la fase de ida.

Hito 3. La primera exportación web arranca en Chromium y vuelve a abrir offline. GitHub informa visibilidad pública en el repositorio de referencia. Se mantiene el trabajo en la rama local y sin publicar. Correcciones de encuadre de caja, gestos, ropa y migración a mora6.

## Build 11 · revisión jugable b75eaa2 · Godot 4.5.1

Entrega parcial jugable. La referencia de GitHub es pública. No se hizo push, no se activó CI y no se publicó un sitio. Se usó el ZIP del kit como raíz de Git local, con historial desde 3b85119. El sello identifica el commit de código previo a generar version.gd y al cierre de documentación. Build 11 es el siguiente en la rama consultada, sin consultar App Store Connect. No se tuvo acceso a las conversaciones previas ni a los dispositivos.

### Medidas comparables

|Indicador|0.5.0|0.6.0|
|---|---:|---:|
|Grilla libre total, u²|1787,00|3564,84|
|Plaza, u²|199,76|401,36|
|Mercado, u²|246,48|688,56|
|Patio, u²|357,96|523,12|
|Interior bruto del mercado|18 × 18|26 × 30|
|Paso geométrico entre góndolas contiguas|1,45|3,45|
|Ancho de vereda longitudinal|1,38|1,85|
|Ambientes domésticos interiores|4|4|
|Canchas en el patio|0|2|
|Sectores y productos|8 y 32|9 y 36|
|Recetas guiadas nuevas, aparte de la combinación libre|0|6|
|Siluetas de ropa, incluida Original|4|8|
|Colores para tela y borde|7 × 7|7 × 7|
|Gustos de helado|3|7|
|Juegos en consola|1|2|
|Scripts de regresión en qa.sh con base anterior|5 heredados|7 en total|

medidas.gd cuenta centros de celdas no sólidos de la grilla de Mora por 0,04. Es una estimación de superficie libre que incluye agua y puede incluir sectores desconectados. No mide distancia recorrida. Patio entre z 3,2 y 13,4. Plaza al oeste de x 5 entre z 22 y 34. Mercado dentro de su planta en cada versión. Se conservaron los anclajes de la casa y el portón para proteger la decoración. El patio creció un 46 %, faltan su segunda extensión y la de los interiores.

### Estado de aceptación y próxima intervención

|Área|Estado y evidencia|Archivo y siguiente paso|
|---|---|---|
|1. Base|Probada la importación y la migración de una partida sintética generada por la versión real 0.5.0. El SHA-256 del JSON anterior se mantuvo. Sin partida ni binario 0.4.2.|memoria.gd, migrar_test.gd. Repetir con una copia 0.4.2 y con un perfil real respaldado.|
|2. Referencias|Se estudiaron las diez capturas. Las evidencias descargables son renders propios. Se reprodujo el síntoma en giro1 y giro4.|giro.gd. Repetir el gesto en el mismo contenedor móvil.|
|3. Cámara y escala|Parcial. Seis tomas antes y después. tarde_test gira 216 veces y comprueba que Mora esté delante de la cámara. La inspección de píxeles fue visual en seis ángulos. La primera persona conserva las extremidades. Recarga en z 66 verificada.|visibilidad.gd, ciudad.gd, limites.gd. Añadir transición y corrección volumétrica de distancia en sólidos. Revisar rótulos, lotes, actores móviles y muebles viejos sobre góndolas desplazadas. Aún hay cortes completos de paredes.|
|4. Interfaz|Parcial. Portada, barra agrupada, pausa táctil, mapa por botones, paneles y tres formatos con Mesa. En vertical aún hay controles pequeños.|vida.gd, casa.gd, inicio.gd. Hacer mapa espacial, reflujo al rotar con panel abierto, ajustes de idioma, movimiento y áreas seguras físicas.|
|5. Súper|Probado recorrido de nueve sectores, escaneo, tarjeta y bolsas. Efectivo, entrega y recarga probados por código. Vistas 21 y 22 muestran el lado cliente y el inverso. Al salir del escaneo se conserva la cesta y se reinicia la pasada.|ciudad.gd, vida.gd, tarde.gd. Completar cola con clientes, contactos de manos, devolución del carrito, terminal y uso individual de electrodomésticos.|
|6. Cocina y ropa|Probados faltantes, cancelación doble, levado, pizza servida, lavado y secado con lluvia. recorrido prueba comer y lavar con la mezcla clásica. Los pasos son guiados por menú y la bacha se resuelve con un toque.|tarde.gd, ambientes.gd. Completar amasado manipulable, utensilios, lavado por etapas, jabón de inventario y puerta animada.|
|7. Patio y construcción|Probados gol y enceste por cruce descendente, interior y pileta renderizados. Implementado traslado de objetos sobre mesa o cama agregada. Tiros con trayectoria predefinida.|juegos.gd, muebles.gd. Agregar puntería libre, rival, rebotes con objetos y más juguetes. Revisar quitar soporte.|
|8. TV y compu|Parcial. Escritorio, dibujo, galería, recetario, parejas, autitos y título de Mini Chef contextual. Capturas 04, 05 y 26.|canal.gd, juegos.gd. Animar cada receta, mejorar controles de consola y agregar cooperación. Falta validar cada aplicación por tacto.|
|9. Personaje y mascotas|Parcial. Cuatro siluetas adicionales, sombrero, manta, nombres, loro y tortuga. Persistencia por claves separadas. Captura 13 y prueba de favorito original.|vestidor.gd, juegos.gd. Completar cuidados y navegación independiente por especie. Probar teclado físico y virtual y más adopciones.|
|10. Transporte y vecinos|Parcial. Bici con canasto, rayos y pedales según desplazamiento. Sabores ampliados. Se conserva el auto simplificado y las rutinas previas.|ciudad.gd. Implementar llegada del auto, anchos propios, invitaciones, parque activo y servicio de mesa.|
|11. Imagen y sonido|Parcial. Animación de manta, caja, modelos y sonidos de la base. Se limitó el bucle del agua. Se mantiene la lluvia amortiguada.|sonido.gd, barrio.gd. Falta ampliar ambientes, pasos por material, reflejos y respuesta al viento. Comprobar reanudación en Safari.|
|12. Distribución|Web local y proyecto Xcode exportados. Bloqueada IPA por ausencia de macOS y Xcode. Sin acceso a Safari, iPhone, iPad ni al flujo autenticado del sitio. No se conoce la causa de la diferencia de versiones.|scripts/web.py. Validar origen, cuenta, redirecciones, HTML, worker y hashes del sitio privado antes de migrar. El paquete nuevo usa index.wasm entero, no presupone el estado de motor0.bin y motor1.bin. Probar actualización desde la web 0.5 instalada.|
|13. Rendimiento|123,36 MB de memoria estática en Linux sin pantalla frente a 113,59 MB de la base 4.5.1. Hay avisos ObjectDB al cerrar algunas pruebas y errores de socket del editor aislado durante importación y exportación. Sin errores de script en la batería.|casa.gd, visibilidad.gd. Medir en dispositivo con Casa → Más → Datos durante 15 minutos. p95, p99, FPS, latencia y temperatura móviles no medidos.|
|14. Pruebas|PBW OK, guardado 0 y 1, MUNDO OK, CIUDAD OK, cuatro perfiles, TARDE OK y MIGRACION OK. FOTOS OK en ddd05bb. Se repitieron portada y caja en b75eaa2 con CAJA OK.|scripts/qa.sh, escenas_qa.gd y carpeta de evidencias. Ampliar pruebas táctiles a cada menú y probar las secuencias completas en dispositivos.|
|15. Entrega|Proyecto, historial local, web, Xcode, guía y evidencia separados. No se incluyeron referencias privadas ni partidas.|JUGAR.md. Verificar acceso y alojamiento privado antes de cualquier despliegue.|

### Cómo repetir

Usar Godot 4.5.1 como godot en PATH. Ejecutar desde una copia limpia. La prueba restaurar altera deliberadamente el perfil temporal.

~~~sh
godot --headless --import
bash scripts/qa.sh
XDG_DATA_HOME=$(mktemp -d) godot --headless -s medidas.gd
mkdir -p evidencia build/web build/ios
touch evidencia/.gdignore build/.gdignore
XDG_DATA_HOME=$(mktemp -d) godot --rendering-method gl_compatibility --audio-driver Dummy -s escenas_qa.gd
XDG_DATA_HOME=$(mktemp -d) godot --rendering-method gl_compatibility --audio-driver Dummy -s giro.gd
godot --headless --export-release Web build/web/index.html
python3 scripts/web.py
godot --headless --export-release iOS build/ios/pbw.zip
~~~

Para incluir migración, importar primero la base 0.5.0 en otra carpeta y ejecutar `BASE_05=/ruta/absoluta/base bash scripts/qa.sh`. En Linux la última exportación deja el proyecto Xcode expandido. Comprimir build/ios completo. No agregar build ni evidencia al repositorio.

### Verificación final del paquete

Chromium local con WebGL 2 por software abrió b75eaa2 con red y tras recarga en modo offline. En una primera ejecución sin pantalla activa no obtuvo WebGL 2. Se repitió con Xvfb activo. Un ensayo con PCK truncado rechazó la instalación y siguió sirviendo el paquete válido. El siguiente worker simulado esperó autorización y luego cambió la versión. Para repetir usar Playwright Python y Chromium, con WEB_DIR apuntando a una copia descomprimida de la web y los scripts de pruebas del ZIP de evidencias. El servidor de prueba se limita a localhost. No se probó el modo instalado de iOS ni la actualización entre dos despliegues reales. Los ZIP web y Xcode pasaron el control de integridad. Se compararon los hashes del manifiesto con los archivos del ZIP y el PCK de Xcode con el exportado.
