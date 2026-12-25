# PBW 0.3 · El mundo de Mora

Versión de prueba en mora-casa-03. El IPA requiere firma. Para conservar datos, respaldá la app y mantené la misma identidad de firma y el mismo contenedor. No desinstales la anterior si querés conservar tu partida. El guardado 3 usa mora3.json y respaldo .old. Al iniciar sin ellos se intenta leer mora2.json, su respaldo y arte.png, sin sobrescribirlos.

## Recorrido

• Tocá el piso para caminar y dos veces para correr. Un dedo gira. Dos desplazan y acercan. Cámara → Foto oculta controles. Tocá para recuperarlos.

• Mapa → Ropa abre el vestidor después de acercarse al mueble. Elegí vestido, short o buzo, las dos filas de colores y accesorios. Girar permite mirar el conjunto. Guardar conserva un favorito. Favorito lo recupera. Listo confirma. Cancelar vuelve al anterior.

• Pincel o escritorio → elegí colores, grosor, flor, corazón, espejo, goma, deshacer o rehacer. Nueva conserva el dibujo anterior. Galería recorre las versiones. Listo cuelga el dibujo y Estampar abre el vestidor con ese diseño. El estampado y los cuadros comparten el lienzo activo.

• Tocá a Luma o deslizá sobre ella. Mochila permite recoger y soltar objetos, y jugar a lanzar. Arrastrá mesa, puf, nido o juguetes. Mantené pulsado para girar o deshacer el último traslado. Casa → alfombra deja elegir forma y color.

• Mapa → Cocina. Abrí la heladera, elegí la merienda, tocá la bacha y después la tabla. Serví o usá la batidora. Tocá la mesa para dejar el plato y otra vez para recogerlo. Mapa → Living. Mochila → Comer. Volvé a la bacha con el plato. Tocá la tele para mostrar el dibujo y la consola para jugar a las parejas.

• Casa → Sonido alterna niveles de música, efectos y fondo. Calidad cambia el objetivo de cuadros y el suavizado. Datos muestra mediciones locales. Para ensayar Aurora.zip copialo a la carpeta de documentos de la app si está expuesta y elegí Casa → Packs → Importar. Admite cinco colores en un manifiesto de formato 1 sin comprimir, con suma SHA-256. No interpreta código. Activar, Original y Anterior permiten cambiar de paleta. La lógica se actualiza con el IPA.

## Cambios y alcance

Se mantienen modelos, ícono, música, controles orbitales y dormitorio originales. Se agregan módulos de ambientes, vestidor con vista en espejo, pintura 1280 × 800 con planos UV, decoración, iconos, interacciones de cocina, living y guardado versionado. Sin conexión, cuentas ni monetización.

Las habitaciones comparten estructura y cambian desde el mapa. No hay escaleras ni recorrido continuo. El espejo es otra vista del personaje. Hay un favorito, tres variantes de ropa además de la original, cinco formas de alfombra, recetas sencillas y un minijuego. Los dibujos se guardan como nuevas versiones PNG sin borrado automático. Revisá espacio disponible. Algunos controles requieren lectura. Persisten los principales cambios, no todas las animaciones, giros, sábanas ni estados transitorios.

No incluye todos los materiales y gestos solicitados, baño, exterior, pileta, colección completa de prendas, fotos importadas, acuarela, balde, física general, exportación de partidas desde la interfaz, paquetes de modelos ni telemetría térmica. Verificar en dispositivo el encuadre, render, audio, carpeta de Archivos, suspensión de iOS, firma, temperaturas y FPS. Los objetivos de calidad no son mediciones.

## Pruebas de desarrollo

Usar exclusivamente un perfil temporal vacío, nunca la partida de juego. prueba.gd crea datos de prueba, restaurar.gd daña intencionalmente el archivo de ese perfil para verificar la recuperación. Ejecutar en ese orden.
 
    godot --headless --import
    godot --headless -s prueba.gd
    godot --headless -s restaurar.gd -- --perfil-vacio

Godot 4.8 local, sin pantalla. Pasaron apertura y menú con eventos táctiles inyectados, A vestuario y cancelación, B trazos a las cuatro esquinas, historial y estampado, C mascota, D alfombra y mesa, E merienda, 30 cambios de ambiente y 18000 pasos adicionales de 33 ms. Guardado y recuperación correctos en dos cargas. Se ejercitaron operaciones directamente por script además de los gestos. Estos ensayos no prueban la imagen final ni el rendimiento de Metal.
