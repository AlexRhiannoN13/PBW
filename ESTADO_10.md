# El mundo de Mora · PBW 0.10.0 · Build 16

Entrega jugable parcial de desarrollo. Código 495aa73 sobre 2f417c6 de mora-expansion-07. La rama partía del Build 15 documentado en ESTADO_09.md. No se agregaron zonas a la ciudad. El supermercado existente ofrece carne en el sector refrigerado de Lácteos.

## Cómo jugar

Descomprimí el ZIP web y, en la carpeta que contiene index.html, ejecutá `python3 -m http.server 8080 --bind 127.0.0.1`. En el mismo dispositivo, abrí http://127.0.0.1:8080/ y tocá ¡A jugar! Para recuperar una partida web mantené navegador, dirección y puerto anteriores. Respaldá la partida antes de cambiar de versión. Si Safari sirve la versión anterior, cerrá las pestañas y volvé a abrir sin borrar los datos del sitio. Comprobá el número de la portada.

Para editar el proyecto abrí project.godot con Godot 4.5.1. Para exportar usá el preset Web con las plantillas 4.5.1.

- Desde el patio acercate al pie derecho de la escalera. Avanzá hacia la izquierda y girá hacia el gimnasio en el descanso. Para bajar recorré el mismo camino al revés. En el tramo inclinado seguí con el mando. También podés tocar la escalera desde el piso correspondiente.
- Tocá la tabla de la cocina. El recetario cuenta ingredientes de casa y mochila. Elegí una receta y tocá Preparar. Seguí las indicaciones de la mesada, el horno o la batidora. El horno avisa al terminar y da 20 segundos de juego para retirar. Una pizza quemada se descarta. La cancelación devuelve ingredientes utilizables a casa.
- El microondas recibe platos servidos. Tocá para abrir, introducir y calentar. Después del aviso tocá para retirar. Comé en el comedor. Tocá la bacha para llevar el plato, abrir, frotar, enjuagar y escurrir. Guardalo desde la heladera.
- En el catálogo de planta baja elegí Mover cocina. Seleccioná la pieza, tocá el piso, ajustá la orientación y confirmá. Rojo indica ubicación ocupada o fuera de la cocina. Si bloquea el acceso, el editor rechaza la confirmación. El historial está en el catálogo.
- En planta alta tocá Cine sucesivamente para cambiar de canal y apagar al completar el ciclo. El living conserva sus propios controles.

## Informe técnico y alcance

### Funciones implementadas

- El mando mueve a Mora sobre una pendiente calculada entre descansos con límites laterales. La altura alimenta la cámara de seguimiento. El atajo por toque sigue usando el recorrido animado previo. La vista subjetiva oculta el nodo de Mora completo y conserva la cámara de tercera persona y su sistema de obstáculos.
- Las ventanas de planta baja tienen huecos reales, vidrio translúcido, bisagras y apertura por proximidad. Se retiraron los carteles exteriores de ambientes.
- El cine usa un SubViewport independiente, textura propia y fuente de audio 3D. Se limita la frecuencia de actualización y se omite el dibujo a distancia. El canal superior se guarda por separado.
- El editor conserva los nodos originales y usa copias temporales para previsualizar. Admite heladera, bacha, tabla, batidora, horno y microondas. Al confirmar actualiza las huellas, los destinos de uso y las grillas de Mora y Luma. El historial comparte instantáneas con el catálogo anterior. La distribución se guarda en cocina16.
- Se conserva el formato de partida 4. El recetario guarda su versión interna y traduce los pasos antiguos de pizza, fideos y licuado. El inventario reserva los insumos al comenzar. La heladera agrupa por tipo y cantidad. Las retiradas son individuales y sucesivas. La mochila conserva su selección múltiple.
- Hay secuencias jugables de pizza, hamburguesa, fideos y licuado. El horno tiene puerta articulada, cinco colores de cocción, señal y humo. La batidora tiene tapa y contenido móvil. El microondas tiene puerta, giro, luz, contador y aviso. El lavado tiene cinco estados de interacción y escurridor.
- Hay paneles dibujados para recetario, heladera y mochila, nuevas ilustraciones y tres indicadores animados asociados a las necesidades existentes.

### Límites y trabajo pendiente

- Las recetas avanzan mediante toques y acciones programadas. No hay manipulación libre de ingredientes, animación individual de cada vertido, corte o agarre, ni selección de coberturas opcionales. La salsa de hamburguesa y el escurrido de fideos están simplificados. La licuadora admite la receta de banana y leche. La bacha recibe el plato directamente. Faltan transporte en manos y lavado por gestos. El microondas admite los platos servidos sin filtrar y su ciclo transitorio se reinicia al cargar.
- La escalera usa una pendiente y la marcha del personaje. Falta ajuste de pies por escalón, transición interpolada a primera persona, barrido de cámara contra objetos y pruebas táctiles prolongadas. Los ventanales altos siguen siendo decorativos. Faltan control manual de hojas, reflejos reales, acabados y revisión de picaportes.
- Se agregaron pesas con movimiento de brazos. Faltan espejo funcional, ajuste fino de agarres y pedales, nueva cinta y mejoras de minijuegos. El jardín, la pileta y los deportes conservan el trabajo anterior. Quedan pendientes hamaca, tobogán, plantas con riego físico y mejoras de agua y vegetación.
- La edición de equipos se limita a la cocina. Falta edición arquitectónica, traslado de mobiliario fijo de otros ambientes, validación exhaustiva de todos los caminos y persistencia del historial. Evitá editar durante una actividad. No se garantiza compatibilidad de todas las distribuciones antiguas con el nuevo microondas.
- Quedan pendientes mapa ilustrado navegable, clima animado, rueda completa, vestidor, pausa, otras ventanas, catálogos adicionales, cierre animado de mochila y selección múltiple directa en heladera. Los paneles todavía usan texto. El diseño actual es una primera iteración. No se dispuso de las referencias externas de conversaciones anteriores.
- Sin mediciones en Safari o iPhone 17 Pro Max. No se certifican 30 ni 60 FPS. Los dos visores de TV y las transparencias requieren perfilado en hardware.

## Resultados de pruebas

Se ejecutaron con Godot 4.5.1 oficial en Linux y perfiles de prueba separados. Los siete scripts terminaron con código 0. La cobertura automatizada verifica estados y posiciones, sin evaluar la calidad del movimiento ni equivaler a una prueba táctil en iOS.

| Script | Resultado observado |
| --- | --- |
| build16_test.gd | Entrada del mando de ida y vuelta en la escalera, visibilidad del avatar, cambio de canal superior sin alterar el inferior, pesas, colisión, rotación, deshacer y rehacer de tabla, recarga, licuado, hamburguesa, fideos, recalentado, lavado y descarte de pizza quemada. |
| casa_test.gd | Cama, giro de puertas, pileta, gimnasio, cine, dos pisos, decoración y pizza hasta comer y lavar. |
| tarde_test.gd | Compras, pago, recarga, levado, cancelación, preparación y lavado de ropa. |
| rueda_test.gd | Acciones de Mora y protección frente al doble toque. |
| expansion_test.gd | Regresión de la expansión previa. |
| vecino_test.gd | Compra, regreso, interacciones, reserva y lluvia. |
| prueba.gd | Regresión general y guardado. Tres muestras de memoria estática de 126776896, 126776840 y 126776840 bytes. Advertencia de objetos al salir. |

- Se generó un perfil con el código 2f417c6, banana en mochila y pizza en reposo. partida15_test.gd verificó en el 16 el inventario, la traducción del paso, la devolución de ingredientes y el guardado. El generador del 15 informó dos recursos al salir. La prueba histórica migrar_test.gd de mora5 no pasó la precondición por falta de su perfil específico y queda pendiente.
- autonomia_test.gd superó 300 segundos en una revisión intermedia después de un primer corte a los 55 segundos. Verificó una compra de Nina sin mover a Mora. No se repitió tras los últimos cambios de cocina.
- Se importó una extracción limpia de 495aa73 sin caché y se ejecutó nuevamente build16_test.gd con éxito. El entorno restringió los sockets TCP del editor durante importación y exportación. Se generaron los archivos web con las plantillas oficiales sin hilos. Chromium cargó WebGL 2 y mostró la portada. Un toque emulado en ¡A jugar! abrió el dormitorio con Mora, Luma y los controles a 640 × 360. El navegador bloqueó audio antes del gesto inicial.
- Capturas originales de Godot en pantalla virtual Linux, renderizador Compatibility con llvmpipe. La comparación usa la misma cámara y el mismo contenido de prueba en la mochila para las versiones 15 y 16. Se inspeccionaron fachada, recetario, heladera y mochila. No son capturas del iPhone.
- Quedan por comprobar manualmente ventanas en movimiento, visibilidad interior y exterior, integridad visual de las posturas, audio espacial, obstáculos en primera persona, recuperación ante interrupciones, las seis piezas en todas las rotaciones, rendimiento móvil y regresión extensa en Safari.
