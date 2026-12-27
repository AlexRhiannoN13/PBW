# PBW 0.11.0-dev · Build 17 · Desarrollo abierto

Rama `casa-integral`. Base recuperable `mora-expansion-07` en `5fa9cb3` (0.10.0, Build 16). Godot 4.5.1. Sin ampliación de ciudad.

La matriz [qa/matriz.csv](qa/matriz.csv) registra 855 criterios. «Pendiente» significa que falta acreditar su cumplimiento, incluso si ya existe código. «Parcial» y «Prueba automatizada» requieren revisión adicional. No hay aceptación final.

## Historial y continuidad

- Hasta `6568485` se trabajó en TV por planta, pera, cámara y recorridos. Evidencia en qa/evidencia. Faltan validación visual de oclusión en todos los ambientes, contacto de manos, obstáculos y transición de escaleras en dispositivo.
- `cc892d4` integra dibujo dividido y cuadro persistente. `b940b10` añade reflejo de Mora sobre fondo fijo y limita el flotador. Revisar pincel fuera del caballete, rendimiento del reflejo y entrada y salida de pileta. Ver capturas.
- `8a2cf1f` sustituye Arco y Aro, conserva Fútbol y Básquet. `9f128ea` integra portón, timbre y cartas. La prueba de cierre separa el paso libre de la presencia de Luma. Las respuestas de correo son predefinidas. Falta vincular las invitaciones con visitantes y entregas.
- Al retomar había cuatro commits locales sobre `6568485`. Se conservaron junto a los cambios pendientes en `844289a` y `1df6313`. El microondas permite 3, 6, 12 o 20 segundos, giro, parada, recarga y vapor. Falta revisar el traslado físico del plato y la sincronización audiovisual.
- `f049900` añade mesadas en cocina y soporte para el microondas. En Decorar → Cocina agregá una mesada y orientá su frente hacia un pasillo. En Mover cocina usá Solo microondas sobre esa mesada o Microondas para mover el conjunto. La separación requiere una mesada añadida, libre y accesible. El aparato adopta su orientación. La partida guarda el tipo de mueble 24 y la apariencia de la base. Respaldá la partida antes de abrirla, el Build 16 no reconoce el tipo 24.

## Validación y ejecución

Abrí project.godot en Godot 4.5.1 y ejecutá la escena principal. Para web exportá con el preset Web sin hilos. Descomprimí la exportación y ejecutá `python3 -m http.server 8080 --bind 127.0.0.1` junto a index.html. Abrí http://127.0.0.1:8080/ en el mismo dispositivo. Conservá el origen y puerto para mantener acceso a los datos locales.

El registro qa/evidencia/estado.txt se actualiza al ejecutar la batería. Los perfiles sintéticos proceden de 363ad31 y 2f417c6. Para repetirla usá un clon con historial, importá primero el proyecto y ejecutá `GODOT=/ruta/al/godot bash qa/regresion.sh`. Cada prueba usa un HOME temporal. Los resultados específicos posteriores están en qa/evidencia/reanudacion. No se midieron FPS ni estabilidad en Safari de iPhone.

## Prioridades anteriores a la ampliación

1. Verificar en iPhone la cocina y el editor con partida antigua y partida nueva. Confirmar que una mesada no bloquee recorridos tras rotar, deshacer, guardar y recargar. Revisar pasos de licuadora y vajilla al interrumpir una receta.
2. Completar las filas parciales antes de ampliar otros sistemas. La redistribución arquitectónica de las dos plantas, el lavadero y el editor general siguen abiertos. Mantener sincronizados límites, posiciones, navegación y migraciones.
3. Para cada criterio de los demás sistemas seguir la fila correspondiente de qa/matriz.csv. Registrar prueba y evidencia antes de cambiar estado. Mantener las capturas de Alex como casos de reproducción.

## Reanudación verificada

En f049900 pasaron mesada_test, microondas_test, build16_test, casa_test, expansion_test y prueba. El modo detallado identificó un SceneTreeTimer retenido por la espera del propio ensayo. Se cambió a una conexión de señal, se liberó la escena y se repitió prueba.gd con salida 0 y sin advertencias. No se repitió toda la batería de 18 sobre f049900.

La exportación de f049900 se abrió con Chromium Linux y WebGL 2 en servidor local. Se verificó el toque en ¡A jugar! y el dormitorio a 390 × 844 y 844 × 390. Las tres capturas están en qa/evidencia/reanudacion. La corrección posterior afecta solo al ensayo. Para repetir la prueba web usá Python con Playwright y Chromium instalado en /usr/bin/chromium y ejecutá `python3 qa/web.py ruta_exportacion ruta_capturas`. Revisá las imágenes además del código de salida.

## Continuidad desde 8755fc1

El código jugable de esta serie llega a `8a0496a` en `casa-integral`. La identificación de `version.gd` sigue siendo 0.11.0-dev, Build 17. La base histórica de las filas 01.01 a 01.04 sigue siendo Build 16. Los datos de una partida real deben respaldarse antes de usarla con el desarrollo.

### Cambios y comprobaciones

- `e6d6be3` amplió la planta baja a 48 por 10,4 unidades y la alta a 38,4 por 10,4. La franja oeste incluye el lavadero. Se reconstruyeron superficies, límites y rutas. La cocina conserva las posiciones guardadas por el jugador. En partidas nuevas se retrasaron heladera, bacha, tabla y licuadora. La prueba de arquitectura controla destinos y rutas, sin acreditar cada ángulo de cámara.
- `c3d422a` añadió puerta, dosificación, lavado, traslado, secado con lluvia, recogida, doblado y guardado. Para reproducirlo, elegí Lavadero, tocá la lavadora y abrí la puerta. Hay pijama y prendas compradas. Agregá detergente y cerrá antes de iniciar. Tras 22 segundos retirá la prenda y usá el tendedero del jardín. El secado demora 16 segundos sin lluvia. Recogé, doblá y volvé al armario. Se probaron la ruta y la recuperación de partida.
- `2be9dac` integró cinco frutas, agua o leche, selección de mezclas, lavado, corte, licuado, bebida y limpieza. En Recetario elegí Licuado. El ensayo reserva cada fruta por separado, completa una mezcla de tres con agua y comprueba la recuperación del giro. La regresión de cocina incluye banana con leche.
- `b633816` revisa accesos al colocar muebles. Una mesa con taza se mueve con ella y solo se retira después de separar la taza. El ensayo comprueba además el historial y la colisión de la colchoneta.
- `117d2bc` conserva el lavado de cinco toques. La vajilla se seca durante cinco segundos. Tocá la bacha para recogerla y de nuevo para guardarla. Se comprobó la recuperación en el escurridor y en manos.
- `f4f104c` incorpora acabados desde Decorar y el icono Casa. Elegí superficie, material y color. Guardar incorpora el cambio al historial. Los acabados son globales por tipo de superficie. Puertas y ventanas conservan la forma original.
- `9686f49` actualiza los estantes según inventario. La heladera muestra hasta doce productos físicos. Elegir varios retira una unidad por producto marcado. Se verificó la devolución de una pera sin duplicación.
- `8a0496a` introduce hornallas independientes, sartén, vuelta de hamburguesa, olla, hervor, campana, apagado de horno y pausas de cocción. El esquema 4 de la cocina migra las etapas anteriores. La prueba visual reveló hojas atravesando una hornalla. Se reubicaron las macetas y se comprobó el volumen libre.

### Cómo retomar

En `qa/matriz.csv`, la columna Trabajo restante separa implementación, ampliación, revisión, verificación y control de entrega. Las filas de revisión siguen abiertas hasta comprobar su alcance. El estado Parcial puede incluir evidencia automatizada de pasos individuales. No equivale a aceptación visual ni táctil. Los registros y capturas de escritorio están en `qa/evidencia`. Para reproducir la recarga usá `godot --headless -s qa/recarga17.gd` con un HOME vacío. Para las capturas de desarrollo usá el mismo motor con pantalla y los scripts de qa llamados salas17, interiores17 y fogones. Esos scripts preparan encuadres y estados específicos. Las rutas se ensayan aparte.

1. Revisar primero 03 a 07, en especial partidas con muebles anteriores sobre la nueva geometría, contacto de pies en escalera, selección de mobiliario original y accesos fuera de las rutas cubiertas.
2. Continuar 10 a 19 y 23. Quedan por completar los contactos de manos, los traslados entre estaciones, el corte táctil, la manipulación de utensilios y el detalle visual de las preparaciones. No todas las recetas tienen el mismo grado de interacción. La ruta del lavadero no acredita el contacto de la prenda con la puerta del armario.
3. Revisar los demás sistemas en la matriz. Persisten pendientes de interfaz infantil, ambientes, limpieza, visitas, compras, fiestas, cultivos, pileta, mascotas, animaciones y sonido. Conservar las dos canchas originales y no ampliar la ciudad.
4. En iPhone físico siguen pendientes Safari local, ambas orientaciones, tacto y rendimiento sostenido. Medir FPS, memoria, tiempos de carga y estabilidad con cámara, espejos, editor y cocina activos. Las capturas de Alex documentan el estado anterior.

### Alcance de la regresión

El registro estado.txt agrupa ejecuciones con Godot 4.5.1 en Linux. Las dos migraciones usan perfiles históricos. El ensayo de autonomía observa cinco minutos de la rutina preexistente de Nina. Se inició antes de corregir las macetas y redondear la olla. Después del cambio se repitieron los ensayos afectados, incluidos arquitectura, hornallas y mesada. El archivo ultimos.log lista siete repeticiones adicionales. Se importó el árbol de juego de 8a0496a en limpio y se repitieron seis pruebas enumeradas en archivo.log. La prueba adicional recarga17 recuperó 3,4 segundos de secado restante. El ZIP web se descomprimió antes de la prueba HTTP en Chromium con WebGL 2 y tacto emulado. Las capturas de inicio, vertical y horizontal están en qa/evidencia/web17. No se midieron FPS físicos.

## Interrupción por presupuesto

Build 17 rechazado en dispositivo. Continuar en [CONTINUIDAD_18.md](CONTINUIDAD_18.md) desde la punta de casa-integral.
