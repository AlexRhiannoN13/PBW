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
