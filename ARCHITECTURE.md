# Arquitectura 0.4

principal.tscn instancia casa.gd. El coordinador conserva el ciclo, despacho táctil y parte de las acciones heredadas. inicio y mando aíslan portada y controles analógicos. taller produce la geometría base. barrio asigna coordenadas a los ambientes, construye el paisaje, abre puertas por proximidad y oculta obstáculos de cámara. ambientes mantiene cocina, living y consola.

Mora y Luma usan amiga.gd, con AStarGrid2D de paso 0,2 para destinos y movimiento analógico por ejes contra rectángulos para control directo. Los muebles integran sus límites en la grilla al confirmar. Los objetos agregados usan transformaciones absolutas. La taza sobre la mesita todavía no mantiene una relación padre-hija.

canal.gd dibuja en un SubViewport 480 × 288, a demanda, a unos 16 Hz máximos. El audio usa efectos existentes. muebles.gd construye miniaturas con las mismas funciones de geometría. memoria.gd valida antes de seleccionar un archivo de recuperación. El almacenamiento local no requiere un servidor de juego.
