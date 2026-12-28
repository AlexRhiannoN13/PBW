# Casa · revisión 18

Base rechazada en iPhone por Alex, rama casa-integral en 761667a. Se cotejaron los cuatro ZIP, la rama remota, los 855 criterios y el árbol anterior 5fa9cb3. La profundidad del módulo pasó de 6,4 a 10,4 en el build 17, pero el ancho quedó en 9,6. El ZIP anterior 8755fc1 y el 761667a indican 17 y contienen paquetes distintos. Las pruebas de escritorio de cocina no identifican la exportación que vio Alex. No se atribuye una causa al teléfono sin telemetría.

Prioridad de trabajo en orden de dependencia
1. Geometría, inventario de colisiones, migración, puertas y pasillos.
2. Visibilidad global, recuperación de cámara, iluminación y validación por horarios.
3. Interacciones domésticas, cocina y paneles.
4. Web con identificador, control de caché, comparativas y regresión.

## Geometría en unidades de Godot

Por planta se midieron los bordes de los pisos y el eje de los cerramientos. En planta baja el eje Z va de −12,8 a 3,2 y los ejes X de −30 a 30. En la superior van de −18 a 30. No se cambió la escala de Mora ni del mobiliario.

| Ambiente | Build 17 | Build 18 |
|---|---|---|
| Lavadero | 9,6 × 10,4 | 12 × 16 |
| Baño | 9,6 × 10,4 | 12 × 16 |
| Dormitorio con vestidor | 9,6 × 10,4 | 12 × 16 |
| Living | 9,6 × 10,4 | 12 × 16 |
| Cocina con comedor | 9,6 × 10,4 | 12 × 16 |
| Playroom | 19,2 × 10,4 | 24 × 16 |
| Gimnasio | 19,2 × 10,4 | 24 × 16 |
| Planta baja | 48 × 10,4 | 60 × 16 |
| Planta alta | 38,4 × 10,4 | 48 × 16 |
| Eje de circulación transversal PB | 48 | 60 |
| Eje de circulación transversal PA | 38,4 | 48 |

El comedor y el vestidor son sectores abiertos dentro de sus ambientes. Los recorridos transversales comparten piso con las habitaciones. No suman superficie adicional. El paso libre del marco de entrada mide aproximadamente 1,97. La prueba pasillos_test atraviesa los nueve vanos de planta baja con ambos personajes en dos sentidos. arquitectura_test consulta el grafo de la planta superior y los accesos a estaciones. La validación no cubre distribuciones arbitrarias de partidas personalizadas.

## Pausa solicitada por Alex al 4 %

Retomar desde HEAD de casa-integral. 6158de4 conserva la auditoría y f96d909 el plano. El último commit guarda la primera revisión de visibilidad con índice espacial, cinco rayos, atenuación por material y recuperación de posición. No se publicó un nuevo build. La versión visible todavía dice 17. No usar los ZIP 17 como evidencia de estos cambios.

Pruebas Godot 4.5.1 Linux sin pantalla en qa/evidencia/18. Pasaron pasillos_test (36 cruces), editor_test, casa_test, mesada_test y build16_test tras corregir accesos. Tras la revisión de cámara pasaron camara_test y arquitectura_test. Espejo y lavadero tienen resultados anteriores a la última revisión. Repetir todo tras integrar. No hay prueba de dispositivo.

Siguiente paso inmediato: validar visualmente visibilidad.gd en los dos pisos, exterior, zoom, tobogán y primera persona. Revisar doble atenuación de árboles, restauración de materiales, geometría móvil, rendimiento y recuperación extrema. Comprobar migración desde una partida 17 con muebles y verificar puertas superiores, escaleras y rutas tras edición. Continuar con iluminación, cocina, ambientes e interfaces según el rechazo. Revisar el mensaje de faltantes de tarde.gd. Pendientes comparativas web equivalentes, identificación de versión y commit, actualización de Service Worker desde ambos ZIP, exportación y regresión completa. El objetivo de 60 FPS y Safari en iPhone 17 Pro Max siguen sin medir.

## Fase 2 · rama opus-build18

Parte de 6fc1f16. No se fusionó con casa-integral. Nada de lo que sigue fue probado en un iPhone.

### Dónde vive cada cosa

| Tema | Archivo | Regla para ampliar |
|---|---|---|
| Oclusión | visibilidad.gd | Todo objeto se clasifica solo. Excepciones con `set_meta("oclusion","unidad")` o `"contenedor"` |
| Toque | casa.gd, muebles.gd | Todo selector consulta `sight.solid(malla)` |
| Partidas viejas | ubicador.gd, memoria.gd | Mueve sólo lo inválido. Copia original en `mora6_N_original_plano18.json` |
| Tema, letra y tablero | interfaz.gd | `tile`, `round_button`, `panel_box`, `corner`. Un menú que deba sobrevivir al giro pone el meta `reabrir` |
| Íconos | dibujos.gd | Lienzo de 64 × 64. Tienen prioridad sobre signos.gd y vida.gd |
| Signos especiales | scripts/simbolos.py | La web no trae tipografías: todo signo nuevo se agrega acá |
| Gestos de cocina | cocina.gd | Cada paso de receta apunta a un gesto en `PASOS`. Uno desconocido usa "llevar" |
| Muebles fijos movibles | muebles.gd `FIXED` | Agregar el nombre. Todo lugar de uso se pide con `at`, `turn` o `front_of` |
| Casa inicial | muebles.gd `STARTER` | Sólo partidas nuevas. `--sin-muebles` arranca vacía para pruebas |

### Medidas

| Qué | Antes | Después |
|---|---|---|
| Parte visible de Mora en la peor de 24 vistas | 0,42 | 0,94 |
| Píxeles quemados en cocina | 48,5 % | 0,2 % o menos |
| Píxeles quemados en baño | 33 a 36 % | cerca de 1 % |
| Regresión completa | 27 pruebas | 34 pruebas, todas pasan en Linux |

Comparaciones en qa/comparacion. Repetir con `qa/regresion.sh`, `qa/silueta.gd`, `qa/luz.gd`, `qa/pantallas.gd`, `qa/cuartos.gd` y `node qa/web.js build/web carpeta`.

La exportación web se abrió en Chromium de escritorio con pantalla táctil simulada: inicio, juego, rueda y giro, sin errores de consola.

### Correcciones a pruebas

- recorrido.gd esperaba ver brazos en primera persona. Desde 0.10.0 se oculta todo el cuerpo; ya fallaba en 6fc1f16. Ahora comprueba eso.
- autonomia_test simula los mismos cinco minutos a cuadro fijo en lugar de esperarlos.
- expansion_test espera ocho pétalos y el cierre.
- El trabajo ipa de iOS corre en esta rama sólo a mano o con `[ipa]` en el mensaje del commit.

### Build 19

- `tareas.gd`: diccionario TAREAS. Una tarea nueva es una entrada con pasos y gestos, y se abre con `g.chef.play(nombre, al_terminar, cada_paso, al_cerrar)`.
- `salon.gd`: juegos de mesa y fichines. Un juego nuevo necesita `empezar_X`, `mover_X`, `dibujar_X`, su nombre en JUEGOS y un mueble con `station(nombre, ...)`.
- `decorado.gd`: lo fijo de la cocina. `fit()` esconde los módulos que tapa un equipo movido.
- `hogar.gd`: PASOS son las divisiones de arriba (x=6 y x=18), con el paso en z=0. De x=6 a 18 está el gimnasio y de 18 a 30 el estudio.
- `barrio.gd`: CHICOS y DIVISION definen los cuartos que ocupan sólo el fondo.
- `espejo.gd`: la cámara mira desde el ojo reflejado con el espejo como ventana. `add(padre, posición, tamaño, otros)`; un solo espejo activo por vez.
- `muebles.gd`: CHORES une un mueble del catálogo con una tarea.
- Pruebas ajustadas por la distribución nueva: posiciones de `casa_test` y `editor_test`, y `espejo_test` ahora revisa tres espejos. Las que lavaban a toques usan `qa/gestos.gd`.

### Build 20

- `tarjeta.gd`: base de todo minijuego en tarjeta. Uno nuevo define `pinta`, `toca`, `arrastra`, `suelta`, `late` y se registra en `casa.overlays`. `foco()` opcional decide qué encuadra la cámara.
- `gente.gd`: PERSONAS define a cada vecino; `spot(tipo, lugar, mira, acción, segundos)` agrega un lugar que se puede ocupar y los caminos lo rodean solos. Un tipo nuevo se suma en `elegir`.
- `fila.gd` y `turno.gd`: fila para cualquier mostrador, con vecinos y Mora mezclados.
- `amigos.gd`, `fiesta.gd`: tarjetas de amistad y cumpleaños.
- `gondola.gd`, `caja.gd`, `mostrador.gd`: súper, heladería y café. `ciudad.gd` SECTORES define los productos.
- `plaza.gd` (AGENDA son las funciones por hora), `veterinaria.gd` (BICHOS), `casas.gd` (RINCON), `calles.gd` (`serie` repite una pieza en muchos lugares con una sola malla).
- `huerta.gd`, `sala.gd`, `musica.gd`, `obras.gd`, `cuentos.gd`, `cielo.gd`, `terraza.gd`, `pasarela.gd`, `remoto.gd`, `compu.gd`: ambientes de la casa.
- Lo que se guarda: nombre del módulo en `GUARDA` de `hogar.gd` y sus funciones `save` y `restore`.
- Capturas: `qa/toma.gd` con el nombre del momento.

### Build 21

- `muebles.gd` OLD_KITCHEN guarda los lugares de fábrica de todas las versiones. Si la cocina cambia otra vez, sumar ahí el lugar anterior.
- `ubicador.gd` `equipment()` devuelve a su lugar un equipo encimado al recuperar una partida.

### Build 22

| Tema | Archivo | Regla para ampliar |
|---|---|---|
| Fachadas | viviendas.gd | `FICHA` casas, `NEGOCIO` comercios, `MORA`. Después de tocar viviendas.gd, parque.gd o molde.gd: correr `qa/hornear.gd`, importar y guardar `mallas/`. ciudad_test avisa si quedaron viejas |
| Parque y animales | parque.gd | Cada pieza es un objeto separado, para que la oclusión no desvanezca todo junto |
| Vida en la calle | vivo.gd | Paseantes, patos, mostradores y sonido por cercanía |
| Dibujos oficiales | arte.gd | `TABLA` para iconos, `OBJETOS` para productos. Todo menú los toma solo |
| Rueda | rueda.gd | Pétalos, encuadre de Mora y tarjeta `objeto()` |
| Tienda de mascotas | veterinaria.gd | Sumar en `COSAS`, `vestir` y `adorno` |

### Build 23 · casas traídas en .glb

1. Guardar el archivo en `modelos/casa_<nombre>.glb`. No viaja en la web: viajan las mallas horneadas.
2. Describirla en `CASAS` de importada.gd: bloque macizo de la planta baja, altura del piso y del suelo, vano de la puerta, choques, buzón y banco. El reparto de piezas depende de los nombres (Muros, Cubiertas, Porche, Puerta, Ventanas, Balcon, Luminarias, Parcela, Vallado, Banco, Buzon, Jardineras, Jardin, Cerezo, Arce).
3. Ubicarla en `ESPECIALES` de ciudad.gd. Con lote propio ocupa 14,7 × 13,2.
4. Correr `qa/hornear.gd`, importar y ciudad_test.

### Build 24 · cuerpos con esqueleto
- esqueleto.gd es la base de todo personaje en .glb con huesos. mora.gd (Titere) y perrita.gd la usan.
- El juego sigue moviendo los nodos de siempre: body, head, eyes, limbs. casa.gd/mover_cuerpos los copia a los huesos al final del cuadro. Nadie más tiene que tocar huesos.
- prenda.gd: cada prenda es la piel inflada y cortada por altura y ancho. Una prenda nueva es una línea en CORTES y su uso en CONJUNTOS.
- Conjuntos modelados: modelos/ropa/<nombre>.glb y su nombre al final de MODELADOS en prenda.gd. Agregarlo a CONJUNTOS en vestidor.gd, subir el máximo de kind en memoria.gd y correr qa/miniaturas.gd.
- modelos/mora.glb y luma.glb son los cuerpos anteriores: quedan en el proyecto y no viajan en la versión web.

### Build 25 · luces, vidrios, cielo, súper, fuente y peatones
- viviendas.gd: `ventana_real` y `vidriera` anotan su hueco y `pared` lo recorta. El vidrio va en el molde `v` (material cristal.gdshader). Después de tocar viviendas, molde, importada, gondolas o fuente: `qa/hornear.gd` e importar.
- luces.gd: `punto(pos, lugar, fuerza, alcance, color)` suma una luz a la ciudad. CUPO es el tope por calidad. Cada fila de `locales` en ciudad.gd recibe sola sus lámparas, su llave y su luz interior.
- firmamento.gd tiene la paleta por hora y las posiciones del sol y la luna; cielo.gdshader dibuja. En un shader de cielo TIME solo existe dentro de `sky()`: hay que pasarlo como parámetro.
- gondolas.gd: un sector nuevo del súper es un color en TONO y un caso en `armar`.
- ciudad.gd: CALZADAS y SENDAS dicen dónde está la calle y dónde se cruza. Una calle nueva se agrega ahí.
- peatones.gd: destinos en SUELTOS; los comercios suman solos su vidriera y su reparo.
- Planta alta de los vecinos: las ventanas siguen con cortina y luz, porque no hay interior arriba.

### Build 26 · oclusión con la forma real
- visibilidad.gd: las mallas propias (ArrayMesh) se prueban con TriangleMesh. Se preparan de a una por vez al empezar. Las primitivas siguen con su caja o esfera.
- `stands`: donde está parada. `holds`: donde está sentada o acostada, nunca se atenúa. `roofs`: hay algo encima.

### Pendiente

- Barrio: canasto además del carrito, decoración de comercios según la estación (hoy cambian árboles y flores), interiores más grandes en las casas de vecinos.
- Casa de Mora: el fondo con pileta y galería todavía no sigue la imagen oficial.
- Meshy, Tripo y Blender no están disponibles en la sesión. Los modelos nuevos se hicieron por código.

- iPhone: toque, tamaño de botones, FPS, sonido, memoria. Los FPS no se midieron.
- Cocina: los gestos se juegan en una lámina. Falta acompañarlos con los brazos de Mora y los objetos 3D.
- Muebles: placard, computadora y planta alta fijos. Giro de 90°.
- Mochila: descartar y favorito. Vestidor, tienda, editor de cara y pintura conservan su diseño, con letra y colores nuevos.
- Ciudad: monedas, tareas, amigos y los demás lugares de las referencias no se empezaron.
