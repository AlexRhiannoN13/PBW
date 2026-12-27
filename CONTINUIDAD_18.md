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
