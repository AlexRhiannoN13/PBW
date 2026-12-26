# La casa de Mora · PBW 0.9.0 · compilación 15

Versión de desarrollo. Base 9363dac de mora-expansion-07, código de juego y exportación f1358ea, pruebas ampliadas en c530226. Se mantuvieron la ciudad, las casas vecinas y los sistemas de guardado. No se usaron créditos de generación de imágenes.

## Cómo recorrer la casa

- Abrí project.godot con Godot 4.5.1 o descomprimí el paquete web y ejecutá `python3 -m http.server 8080 --bind 127.0.0.1` en la carpeta del index.html. En el mismo dispositivo abrí http://127.0.0.1:8080/ y tocá «¡A jugar!». Para conservar las partidas web mantené el mismo origen, puerto y navegador. Respaldá tus datos antes de reemplazar la versión anterior.
- En el dormitorio tocá la cama para dormir. Probá cambiar las sábanas, guardar y volver a entrar. Elegí otra habitación para levantarte. Las puertas se abren por proximidad. Un toque mantiene la apertura y otro restaura el cierre automático cuando se alejan Mora y Luma.
- Tocá la computadora del living para ver la postura y el teclado antes de abrir las actividades. En cocina, reuní los ingredientes del recetario e iniciá Pizza de Mora. Avanzá por la preparación y respetá los tiempos de espera. Tocá el comedor para comer y la bacha para lavar.
- Desde el mapa elegí Playroom o Gimnasio. La escalera está del lado del patio. Probá el sillón, la pantalla, los mandos, el oso, el xilófono y el caballete. En el gimnasio hay pedales, cinta, yoga, rebote y baile. Para bajar elegí un destino de planta baja o usá la escalera.
- En el jardín tocá la escalerilla, desplazate por el agua con el mando, probá el flotador y volvé a tocar la escalerilla para salir. Tocá el arco o el aro para jugar.
- En el vestidor elegí la ropa y sus colores, girá el personaje, seleccioná uno de tres espacios y guardá el conjunto. En Decorar elegí una categoría y un objeto, mové la previsualización a una zona libre y probá Girar y Acabado antes de confirmar. El catálogo reúne 24 opciones en 16 categorías.

## Pruebas y evidencia

| Entorno | Resultado y alcance |
|---|---|
| Godot 4.5.1, Linux, sin pantalla | scripts/qa.sh terminó con código 0. Pasaron prueba, restaurar, comprobar, recorrido, perfiles, tarde_test y casa_test. También pasaron rueda_test, vecino_test y expansion_test por separado. |
| Partida anterior | Se creó una partida de prueba con la base 0.8.0 y se leyó en 0.9.0 con scripts/migracion.gd. La leyenda del script indica versiones del formato. No se probaron partidas privadas. |
| Dormitorio y puertas | casa_test comprueba la posición local sobre el colchón con tolerancia de 0,01 unidades, giro corporal, visibilidad y recarga del descanso y del color de manta. La ampliación comprueba el giro y cierre de las puertas. |
| Agua y plantas | Entrada, flotador, salida, escalerilla en ambos sentidos, recorrido al altillo, recarga arriba y regreso al dormitorio. |
| Actividades | Se comprueban postura y activación del teclado, material del televisor, llegada al sillón y al oso, cinco estados de gimnasio y movimiento de las dos pelotas. Pizza con ingredientes provistos por la prueba, siete etapas y cambios del plato de servido a sucio y a limpio. |
| Personalización | Se recargan ropa deportiva, mochila y conjunto de pileta. Se rechaza una posición ocupada en el gimnasio y se confirma otra con giro y acabado. Se verifica el acabado y el piso tras recargar. |
| Web | Exportación release sin hilos. Se verificaron por HTTP los SHA-256 de build.json. Chromium con WebGL 2 y SwiftShader a 640 × 360 mostró el menú y el dormitorio jugable después del clic. El navegador restringió el audio previo al gesto. No se evaluó la mezcla de sonido. |

Para repetir la prueba doméstica, importá el proyecto y ejecutá `XDG_DATA_HOME=$(mktemp -d) godot --headless -s casa_test.gd` en Linux. Los recorridos automatizados llaman acciones del juego y avanzan el tiempo por pasos. No cubren la precisión táctil de todos los botones. Dos pruebas anteriores emiten advertencias de instancias ObjectDB al cerrar. La ejecución con gráficos por software avisa que no puede cambiar V-Sync. Quedan pendientes sesiones prolongadas, memoria y FPS en iPhone 17 Pro Max y Safari, audio y reanudación tras pasar a segundo plano.

## Comparación visual

El paquete de informe incluye las carpetas antes (0.8) y capturas (0.9). inicio, cama y pileta permiten comparar las mismas situaciones. fotos_09.gd toma imágenes del render de Godot con posiciones y cámara preparadas, encuadre exterior amplio y HUD oculto en varias tomas. web09 y game09 muestran el navegador con su interfaz normal.

La cama ahora sostiene a Mora, con la cabeza sobre almohadas y una manta que llega cerca de la cara. La fachada incorpora hastial, ventanas con jardineras, dos niveles y escalera exterior. La piscina muestra el fondo, baldosas y ondas. Frente a las referencias, la escena sigue siendo más geométrica y luminosa, con menos detalle textil, vegetación, reflejos y contraste de sombras. Las áreas claras de la cocina pierden detalle al mediodía.

## Alcance pendiente

- Se conservaron las dimensiones principales y la circulación de planta baja. La ampliación se concentró arriba. La computadora sigue en el living. Falta ampliar cocina y comedor, completar muebles manipulables, cajones y el trabajo de manos y agarres.
- El agua utiliza sombreado y ondas aproximados. Faltan refracción física, salpicaduras más elaboradas y la gama completa de inflables. Los tiros de pelota siguen trayectorias guiadas.
- La pizza tiene la secuencia física más desarrollada. Faltan manipulación libre de cada ingrediente, servicio compartido completo y animación y sonido específicos para cada objeto.
- El vestidor incluye doce diseños base y accesorios. Faltan variantes, miniaturas individuales para todas las piezas y cambios automáticos por clima. Algunos objetos del catálogo son ornamentales. No se verificaron todas las rotaciones, solapamientos ni combinaciones de deshacer y duplicar.
