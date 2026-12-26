# El mundo de Mora · 0.8.0 · build 14

Primera entrega parcial de la expansión. Rama mora-expansion-07. La base jugable es el ZIP Godot 0.7.0 build 13 sincronizado en 6935fceeb2cfed22d412b226a411c77884eebc53. El ZIP Web recibido se verificó como archivo de referencia. El paquete nuevo se exportó desde el proyecto con Godot 4.5.1, Compatibility, Web sin hilos y scripts/web.py. Revisión de código 8a334b96c14bcc462a6714da7e503b0baf5614f5.

## Cómo probarlo

1. En a-Shell, descomprimí el ZIP Web en una carpeta propia. Desde la carpeta que contiene index.html, ejecutá `python3 -m http.server 8080 --bind 127.0.0.1`.
2. Con el servidor activo, abrí http://127.0.0.1:8080/ en Safari. Verificá la versión abajo a la derecha y tocá Jugar. iOS puede suspender a-Shell. Si deja de responder, volvé a a-Shell y comprobá el servidor. No abras index.html como archivo.
3. Antes de actualizar, guardá y hacé un respaldo desde el juego. Conservá el mismo navegador, host y puerto para mantener el almacenamiento local. Si el sitio ofrece una actualización, aplicala después de guardar. No borres los datos del sitio.
4. Abrí Mapa, elegí Jacarandás o Rosales y acercate al poste con botón dorado. Tocá la dirección para llamar. Entrá por el centro de la puerta y tocá al habitante para saludarlo. La lista de conocidos se guarda con la partida.
5. Tocá a Mora, Luma, una persona o el sofá. En el súper tocá una góndola y elegí un producto por precio. La lista permite continuar la compra. En casa abrí Mochila, elegí varios y tocá Guardar uno de cada. Los repetidos quedan agrupados.
6. Para editar, importá PBW/project.godot desde el ZIP Godot. Usá perfiles de prueba descartables para los scripts de QA.

## Alcance y límites

- El límite sur pasó de 69,86 a 97,86. Hay dos calles nuevas, diez viviendas con entrada, timbre, plantas y mobiliario sencillo y diez residentes nuevos. Los residentes alternan entre casa y la puerta durante el día, esperan bajo techo si llueve y responden al timbre. Comparten una planta y varias combinaciones de color y techo. Faltan familias, agendas complejas, reservas compartidas, interiores completos, mayor variedad y la escala urbana total.
- Nina usa A* para ir al mercado, elegir una pera, pasar por caja y regresar una vez. Su destino de casa sigue siendo un punto de la ciudad original. Su rutina vuelve a empezar al cargar. Otros personajes aún siguen rutas simples. No se garantiza separación entre todos los actores.
- Rueda animada con ilustraciones, acciones de sofá, góndolas con precios, mochila agrupada y filtros. La selección transfiere una unidad por tipo en casa. Quedan pendientes el arrastre, la mochila ilustrada completa, iconos específicos para todos los productos, una cola cancelable completa y varias acciones sociales físicas.
- Se conservan los comercios, parque, cocina, ropa, mascotas y clima de la base. Quedan pendientes las filas y cajas múltiples, el desarrollo físico de cada etapa de pizza y deportes, remodelación de casa y comercios, animaciones, audio y el acabado visual de las nueve referencias. No hay IPA.

## Pruebas

En Linux, scripts/qa.sh pasó con 4.5.1 y perfiles temporales. Incluye prueba, restaurar sobre la partida anterior, comprobar, recorrido, cuatro perfiles y tarde_test. Las pruebas ejercitan lógica con gestos simulados y llamadas directas. Dos procesos antiguos avisaron de instancias sin liberar al salir. No hubo errores de script en la ejecución conjunta. También pasaron rueda_test, vecino_test y expansion_test, incluida la navegación a diez interiores, timbres, guardado de amistad, transferencia sin duplicados y límites de la rueda en dos orientaciones.

autonomia_test corrió 300,016 segundos reales sin renderizado en Godot 4.7.2 sobre una revisión intermedia, antes del ajuste final de interfaz y techos. Mora permaneció quieta. Nina llegó a casa con una bolsa y un solo pago. Entre los 90 y los 300 segundos hubo 5774 nodos y entre 103442700 y 103447740 bytes de memoria estática de Godot en las muestras cada 30 segundos. Esto no mide la memoria total ni sustituye una sesión prolongada en dispositivo.

Las capturas de Godot son renders de Mesa por software con objetos cargados para la prueba. Se verificó por HTTP la integridad de los archivos declarados en build.json y el arranque en Chromium con WebGL 2. Quedan por probar Safari, a-Shell, áreas seguras, actualización sin conexión, audio en dispositivo, rendimiento y memoria en iPhone. La prueba de cocina confirma estados lógicos, no toda la secuencia audiovisual solicitada.

Se creó una partida en el proyecto 0.7.0 y se abrió con scripts/migracion.gd en 0.8.0. Pasaron las comprobaciones de ropa, dibujo, objeto en mano, lluvia, alfombra, mesa y guardado. La prueba no cubre todas las versiones anteriores. La última corrección de visibilidad del techo se verificó en imágenes después de la batería general. En algunas perspectivas el toldo sigue ocultando parte del visitante.
