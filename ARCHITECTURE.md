# PBW 0.6.0 · compilación 11

casa coordina visibilidad.gd y el estado de vida. limites.gd define la extensión y la grilla. tarde.gd usa city.stock y el bloque tarde para caja, cocina y lavado. juegos.gd implementa deportes, escritorio, consola y mascotas. El coordinador conserva acciones heredadas.

---

## Historial

# PBW 0.5.0 · compilación 10

ciudad.gd construye locales, frente de entrada, plaza, vecinos, vehículos y vegetación. vida.gd gestiona la interacción, la pausa, la mochila, la apariencia y la comida. casa.gd enlaza los dos módulos al guardado y a la cámara. La misma grilla cubre casa y barrio. El mapa pide rutas a pie a esa grilla y ajusta la velocidad exterior si se eligió un vehículo.

Al agregar un producto revisar SECTORES, fruit, color, icon y dest. Los mostradores y las personas necesitan claves únicas en home.items. Las coordenadas de acercamiento de cada mostrador viven en sections.

---

## Archivo de versiones anteriores

# Arquitectura 0.4

principal.tscn instancia casa.gd. El coordinador conserva el ciclo, despacho táctil y parte de las acciones heredadas. inicio y mando aíslan portada y controles analógicos. taller produce la geometría base. barrio asigna coordenadas a los ambientes, construye el paisaje, abre puertas por proximidad y oculta obstáculos de cámara. ambientes mantiene cocina, living y consola.

Mora y Luma usan amiga.gd, con AStarGrid2D de paso 0,2 para destinos y movimiento analógico por ejes contra rectángulos para control directo. Los muebles integran sus límites en la grilla al confirmar. Los objetos agregados usan transformaciones absolutas. La taza sobre la mesita todavía no mantiene una relación padre-hija.

canal.gd dibuja en un SubViewport 480 × 288, a demanda, a unos 16 Hz máximos. El audio usa efectos existentes. muebles.gd construye miniaturas con las mismas funciones de geometría. memoria.gd valida antes de seleccionar un archivo de recuperación. El almacenamiento local no requiere un servidor de juego.
