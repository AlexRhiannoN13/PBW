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

La batería recuperada de 18 pruebas figura en qa/evidencia/estado.txt. Los perfiles sintéticos proceden de 363ad31 y 2f417c6. Para repetirla con las dos pruebas nuevas usá un clon con historial, importá primero el proyecto y ejecutá `GODOT=/ruta/al/godot bash qa/regresion.sh`. Cada prueba usa un HOME temporal. Los resultados específicos posteriores están en qa/evidencia/reanudacion. No se midieron FPS ni estabilidad en Safari de iPhone.

## Próximo punto

1. Verificar en iPhone la cocina y el editor con partida antigua y partida nueva. Confirmar que una mesada no bloquee recorridos tras rotar, deshacer, guardar y recargar. Revisar pasos de licuadora y vajilla al interrumpir una receta.
2. Completar las filas parciales antes de ampliar otros sistemas. La redistribución arquitectónica de las dos plantas, el lavadero y el editor general siguen abiertos. Mantener sincronizados límites, posiciones, navegación y migraciones.
3. Para cada criterio de los demás sistemas seguir la fila correspondiente de qa/matriz.csv. Registrar prueba y evidencia antes de cambiar estado. Mantener las capturas de Alex como casos de reproducción.

## Reanudación verificada

En f049900 pasaron mesada_test, microondas_test, build16_test, casa_test, expansion_test y prueba. El modo detallado identificó un SceneTreeTimer retenido por la espera del propio ensayo. Se cambió a una conexión de señal, se liberó la escena y se repitió prueba.gd con salida 0 y sin advertencias. No se repitió toda la batería de 18 sobre f049900.

La exportación de f049900 se abrió con Chromium Linux y WebGL 2 en servidor local. Se verificó el toque en ¡A jugar! y el dormitorio a 390 × 844 y 844 × 390. Las tres capturas están en qa/evidencia/reanudacion. La corrección posterior afecta solo al ensayo. Para repetir la prueba web usá Python con Playwright y Chromium instalado en /usr/bin/chromium y ejecutá `python3 qa/web.py ruta_exportacion ruta_capturas`. Revisá las imágenes además del código de salida.
