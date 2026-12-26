# PBW 0.6.0 · compilación 11

Usar scripts/qa.sh con perfiles descartables. Para medir geometría usar medidas.gd. La serie visual combina escenas_qa.gd, giro.gd y scripts/caja_qa.gd. Ver ESTADO_06.md para las instrucciones y la diferencia entre pruebas simuladas y pruebas físicas.

---

## Historial

# PBW 0.5.0 · compilación 10

Se ejecutaron prueba.gd, restaurar.gd, comprobar.gd, recorrido.gd y scripts/perfiles.gd en Godot 4.8 en directorios aislados. GitHub Actions ejecutó las pruebas de mundo y ciudad con Godot 4.5.1 para web y obtuvo 25 PNG en el flujo gráfico. Se comprobó la pausa con toques simulados, el cambio de color en los vértices, los seis destinos nuevos, la compra de ocho artículos, el guardado en casa y el ciclo de cocina y lavado.

Se creó una partida con el paquete 0.4.2, se cargó en 0.5.0, se guardó y se volvió a abrir. Se comprobaron la ropa, el dibujo, la alfombra, el objeto en la mano, la lluvia y los nuevos datos de mochila, mascota, piel y estación. El JSON anterior permaneció idéntico. Los recorridos usan también llamadas directas del motor, por lo que no acreditan cada gesto sobre una pantalla real.

Para repetir el recorrido usar un directorio de usuario descartable y ejecutar XDG_DATA_HOME=$(mktemp -d) godot --headless -s recorrido.gd desde Linux. No apuntar los scripts de prueba a partidas personales.

---

## Archivo de versiones anteriores

# Validación

Usar una copia aislada de datos. restaurar.gd simula daños intencionalmente en una partida de prueba. No usar el contenedor personal.

En Linux con Godot instalado, desde la raíz del proyecto:

~~~sh
export XDG_DATA_HOME="$(mktemp -d)"
godot --headless --import
godot --headless -s prueba.gd
godot --headless -s restaurar.gd -- --perfil-vacio
XDG_DATA_HOME="$(mktemp -d)" godot --headless -s comprobar.gd
~~~

Verificar PBW OK, ambos mensajes PBW guardado, MUNDO OK y ausencia de SCRIPT ERROR. prueba.gd mezcla gestos sintéticos y métodos directos. Ejecuta 30 cambios de destino y 18000 pasos extra. comprobar.gd comprueba siete destinos, la distancia de cada paso, las selecciones de TV, una taza sobre una mesa, historial, guardado, mando y creación de ZIP. El flujo gráfico escenas_qa.gd toma imágenes con Mesa y Godot Compatibility.

En desarrollo se verificaron adicionalmente cuatro partidas con dibujos separados y la lectura de una partida v3 con comparación SHA-256 del JSON original. Pendiente validar en iOS firmado, Safari y modo sin conexión tras cerrar completamente la PWA.
