# PBW 0.12.0-dev · build 26 · rama opus-build18

Transparencias innecesarias (capturas de Alex en iPhone, build 25)
- Lo que está debajo de Mora ya no se borra: laguna, puente, cancha, mantel y cama. Vale para todo el mundo: antes se medía con la caja que envuelve al objeto y ahora con su forma real.
- Los techos y frentes se abren del todo. Antes quedaba un velo encima de Mora.
- Un puente o un cantero donde está parada solo se atenúa si la tapa de verdad.
- El techo de tres casas de vecinos no se reconocía como techo por la enredadera que cuelga. Corregido.

Detalles
- En el picnic Mora se sienta en el mantel; antes flotaba al lado.
- La ventana del dormitorio muestra la hora: cielo de noche y luna, atardecer, día.
- Los pizarrones y cuadros reciben la luz del cuarto y no brillan solos de noche.

oclusion_test suma siete lugares desde ocho ángulos y el techo de cada local.

# PBW 0.12.0-dev · build 25 · rama opus-build18

Luces y vidrios
- Las ventanas de la calle son vidrio de verdad en negocios y plantas bajas: la pared tiene el hueco y se ve lo que hay adentro. De noche brillan desde lejos.
- Luces reales en faroles, porches, comercios y casas. Van a los puntos más cercanos a Mora, con un tope según la calidad elegida.
- El súper tiene doce lámparas y cada comercio cuatro. Junto a cada puerta hay una estrella que prende y apaga ese local.
- Adentro de un local manda la luz de adentro: de noche ya no se ve violeta.
- Faroles nuevos en las calles de las casas.

Cielo
- Amanecer, día, atardecer y noche con colores propios que cambian de a poco. Sol, luna con cráteres y fases, estrellas que titilan, vía láctea, estrella fugaz, nubes con textura, cielo de lluvia y arcoíris.
- Las sombras siguen al sol o a la luna.
- En la calle se puede levantar la vista con el dedo. Al caminar, la cámara vuelve sola.

Súper
- Nueve góndolas distintas, llenas y con precios: verdulería con cajones y toldo, heladera con puertas de vidrio, frascos de golosinas, canastos de pan, perchero, electro y más. Islas de ofertas nuevas.

Plaza
- Fuente nueva de tres platos con agua que cae, chorros y luz. Mora tira una moneda, pide un deseo y la fuente baila en colores.

Peatones
- Once personas que eligen a dónde ir: vidrieras, bancos, laguna, fuente, juegos. Cruzan por la senda, miran a los dos lados y las bicis les ceden el paso.
- Saludan a Mora, charlan entre ellas, abren el paraguas o se refugian bajo un toldo, y de noche vuelven a su casa. Si se las toca, responden.
- Los vecinos también cruzan por la senda. Sendas nuevas en las calles de las casas y frente al café.

Correcciones
- Un cantero tapaba la vereda de los comercios y obligaba a bajar a la calle.

Pruebas nuevas: luces_test y peatones_test.

# PBW 0.12.0-dev · build 24 · rama opus-build18

Mora y Luma nuevas, modeladas en Blender
- Mora de la lámina definitiva, con esqueleto: dobla codos y rodillas, inclina el cuello y le rebota la cola de pelo. Parpadea, sonríe, mastica y se pone triste si algo le falta.
- Luma ahora es una perrita. Se sienta sola cuando espera, se acuesta a dormir, jadea al correr, mueve la cola y ladra. Los accesorios de Huellitas viajan con su cuello y su cabeza.
- Los doce conjuntos del vestidor están rehechos: la ropa sigue el cuerpo y se dobla con él. Faldas con tablas, capa, botas y puños.
- Siete conjuntos modelados en Blender: jardinero, piloto con botas, vestido, pijama de nubes, deportivo, invierno con gorro y bruja con sombrero y capa.
- Vestidor nuevo: diecinueve miniaturas de Mora vestida, accesorios y colores en dibujos, tres perchas para guardar conjuntos. Mora se ve entera con el teléfono parado o acostado, y Luma la acompaña.
- Los tonos de piel, pelo y ojos del editor siguen funcionando.
- Retrato, íconos y dibujos de las dos actualizados.

Correcciones
- Las poses que una actividad pone al final del cuadro no llegaban al cuerpo. Se resolvió para todas: la hamaca fue donde se vio.
- Altura de Mora en la hamaca, el subibaja, la calesita y la bici. Altura de la guitarra.
- espejo_test medía la primera pieza de Mora aunque estuviera oculta. Ahora mide todas las visibles y que usen su mismo esqueleto.

Prueba nueva: cuerpos_test.

# PBW 0.12.0-dev · build 23 · rama opus-build18

- Primera casa modelada afuera, en Blender: la casa azul, con su lote completo en la esquina de Rosales. Vive Paz.
- Se entra por su puerta de arco, tiene interior amueblado más grande, se le prenden ventanas y faroles, el banco se usa y el buzón es el timbre.
- Proceso general para sumar más casas en .glb: importada.gd separa el modelo en partes, abre el hueco de la puerta, ajusta colores y arma las mallas.
- ciudad_test mide cuánto se alejan los paseantes, no dónde terminan: uno podía volver al punto de partida y dar una falla falsa.

# PBW 0.12.0-dev · build 22 · rama opus-build18

Diseños oficiales
- Mora con la cara, el pelo, el buzo de estrella y la mochila de las láminas.
- Rueda de la lámina 4: ocho pétalos alrededor de Mora, que mira de frente y saluda. Botones e indicadores nuevos.
- Dibujos de las láminas en la mochila, el súper, la cocina y las fichas.
- Cinco modelos de casa repartidos entre los vecinos, nunca dos iguales seguidos. Cuatro comercios nuevos. Fachada nueva en la casa de Mora.
- Carpeta disenos: láminas originales y cada pieza recortada, con fondo gris y transparente.

Ciudad viva
- Veredas más anchas con mesas y sombrillas. Comercios separados y reubicados.
- Parque grande con laguna, puente, patos que vienen a comer, glorieta, picnics, canchita y juegos.
- Paseantes con perro y correa, bici y monopatín. Vecinos que llevan su mascota a la veterinaria.
- Lola prepara el helado bola por bola en el mostrador. También se ve el que arma Mora. Los vecinos se van con el suyo en la mano.
- Tienda en Huellitas: nueve accesorios que la mascota lleva puestos y quedan guardados.
- Ventanas que se encienden de noche. Pájaros, murmullo, risas, perros y patos según dónde esté Mora.

Correcciones
- Una burbuja de la rueda podía encimarse con otra por el ancho de la letra.
- El primer botón de la ficha de mascotas tapaba parte de los de abajo.
- La correa se estiraba cuando el perro reaparecía a la mañana.

Prueba nueva: ciudad_test.

# PBW 0.12.0-dev · build 21 · rama opus-build18

- Cocina adelantada en partidas viejas: las de los builds 15 y 16 dejaban la mesada sobre la mesa y el microondas adelante. Ahora cada equipo que nadie movió va al fondo, venga de la versión que venga. Lo movido a mano se respeta y lo encimado vuelve a su lugar.
- Nina ya no se queda parada en la puerta de su casa: si no tiene camino, lo vuelve a pedir.
- Prueba nueva: cocinas_test.

# PBW 0.12.0-dev · build 20 · rama opus-build18

Casa
- Invernadero con cuatro canteros: plantar, regar, cosechar y cocinar con lo cosechado. Torta de frutillas nueva.
- Cine con cuatro cortos y pochoclos. Estudio de música con cinco instrumentos, grabación y micrófono.
- Taller creativo: jarrón, collar, robot y barrilete, que se guardan, se exponen y se regalan.
- Biblioteca con tres cuentos para tocar. Terraza con telescopio, cinco constelaciones, hamaca paraguaya y macetas.
- Vestidor con seis disfraces y desfile. Tele con control remoto y compu con escritorio propio.

Barrio
- Trece vecinos con personalidad, gustos, casa, amigos y rutina. Reservan lugar, hacen fila y se esquivan.
- Amistad en cuatro niveles que se guarda y nunca baja: charlar, jugar, regalar, merendar, visitar, invitar y festejar cumpleaños con velas, piñata y baile.
- Súper con nueve sectores, listita de receta, carrito, tres cajas con fila, lector, pago y bolsas. Tito repone.
- Heladería y café para armar el pedido, comer en la mesa o llevar.
- Plaza: hamacas, subibaja, calesita con sortija, arenero y escenario con taller, títeres o banda según la hora.
- Veterinaria: seis animales con su historia; revisar, jugar y dar de comer hasta encariñarse, adoptar y ponerles nombre.
- Diez casas para visitar, cada una con su actividad y una repisa donde quedan los regalos de Mora.
- Veredas con faroles que se prenden de noche, cestos, canteros y carteles.

Correcciones
- Los vecinos ya no quedan girando alrededor de una esquina ni atraviesan a quien está parado.
- Al anochecer cada uno corta lo que hace y vuelve a su casa.
- Los carteles no se ven espejados desde atrás.

Pruebas nuevas: ambientes_test, gente_test, comercios_test y plaza_test.

# PBW 0.12.0-dev · build 19 · rama opus-build18

- Cocina nueva contra la pared del fondo: alacenas, azulejos, estantes, campana, despensa y lámparas; adelante, isla con cuatro banquetas y mesa familiar con ocho sillas. Una cocina vieja sin tocar pasa a la nueva; si algo se había movido, se respeta.
- La pizza sale entera y grande. Mora se sienta y agarra de a una porción triangular, con queso que se estira.
- Las tareas de la casa se juegan con las manos, como la cocina: bañarse, dientes, peinarse, lavar los platos, todo el circuito de la ropa, ordenar, regar y dormir.
- Planta alta dividida en playroom, gimnasio y estudio de baile, con el mismo tamaño total.
- Playroom: pool, ping pong, metegol, pinball y tres fichines que se juegan de verdad, con récords guardados. También se abren desde la compu y la consola los tres fichines y el pinball.
- Gimnasio: el gesto mueve a Mora. Bolsa de boxeo nueva. Espejos con reflejo geométrico de Mora y los aparatos.
- Baño y lavadero ocupan el fondo; adelante queda una sala libre en cada uno.
- Dificultad de ping pong según cómo va el partido.
- Mora espera con gestos propios (mira, saluda, se estira, salta) y cambia de pose sin saltos.
- Prueba nueva: salon_test juega todas las tareas y los siete juegos hasta el final.

# PBW 0.12.0-dev · build 18 · rama opus-build18

- Oclusión única por silueta completa para muros, techos, árboles, muebles, juegos y MultiMesh. Lo que se ve transparente no frena el toque.
- Luz de cocina y baño corregida. Posiciones y colisiones validadas al recuperar partidas, con copia del guardado original.
- Interfaz nueva: necesidades, reloj, botones redondos, rueda de ocho pétalos, mapa, mochila, heladera, recetario, hornallas y catálogo con dibujos propios. Se rearma al girar el teléfono.
- Cocinar con las manos: once gestos para los 56 pasos de las siete recetas. Luma ayuda si se la toca.
- Cama, sofá, tele, biblioteca, comedor, bañera, tocador y lavarropas se mueven y giran. Nueve piezas nuevas en el catálogo.
- Partidas nuevas con 32 muebles puestos. Un toque usa el asiento o la lámpara; dejar apretado lo levanta.
- Pruebas nuevas: oclusión, restauración, cocina, muebles, casa amueblada e interfaz. CI habilitado en esta rama.

Detalle y pendientes en [CONTINUIDAD_18.md](CONTINUIDAD_18.md).

# PBW 0.10.0 · compilación 16 · entrega parcial

- Recorrido con el mando entre las dos plantas, descanso en L, guardado en escalera y ocultación del personaje en primera persona.
- Planta baja con huecos de ventana, cristal translúcido, hojas por proximidad y fachada sin nombres.
- Televisor independiente del playroom con visor y sonido espacial propios. Pesas interactivas en el gimnasio.
- Inventario conjunto para recetas, conservación de cantidades al reservar y cancelar, conversión de recetas antiguas y acceso directo desde la tabla.
- Pizza de 16 pasos, hamburguesa, fideos y licuado. Incorporación de carne al supermercado existente. Horno con cristal, cambios de cocción, aviso, margen de retirada y descarte tras quemarse.
- Microondas con puerta y giro del plato, licuado con tapa y lavado por etapas con esponja y escurridor.
- Edición de seis piezas de cocina, actualización de colisiones y rutas, ajuste a grilla, deshacer, rehacer y distribución guardada.
- Paneles ilustrados de cocina, mochila y heladera. Cantidades agrupadas e indicadores de necesidades con iconos animados.

Consultá ESTADO_10.md para conocer las simplificaciones, pruebas y pendientes.

# PBW 0.9.0 · compilación 15

- Fachada con dos plantas, escalera exterior, cámara por piso, playroom y gimnasio.
- Corrección de la posición al dormir, manta personalizable, puertas, escritorio, televisión y preparación de pizza.
- Pileta con fondo y movimiento libre, flotador, escalerilla, reposera, básquet y fútbol.
- Conjuntos guardados, catálogo por categorías y acabados persistentes en ambos pisos.
- [Guía, pruebas, comparación visual y funciones pendientes](ESTADO_09.md).

# PBW 0.8.0 · build 14

- Jacarandás y Rosales con diez timbres, habitantes y viviendas visitables.
- Ruta de Nina por la cuadrícula de navegación, memoria de conocidos y mallas compartidas.
- Rueda ilustrada, acciones de sofá, precios en góndolas y mochila con categorías y cantidades.
- Pruebas y guía en [ESTADO_08.md](ESTADO_08.md).

# PBW 0.6.0 · compilación 11

Se amplían plaza, patio y mercado, con nueve sectores. Se incorpora pago de juguete, seis recetas guiadas, lavado por fases, cancha, aro, escritorio, autitos, cuatro cortes, sombrero, loro y tortuga. Ver ESTADO_06.md para las limitaciones y las pruebas.

---

## Historial

# PBW 0.5.0 · compilación 10

Se trasladó la heladería al barrio junto a la plaza, el café y la veterinaria. El súper tiene ocho sectores y 32 productos. Se agregaron la caja, bolsas o entrega, mochila, guardado por tipo, cocina de dos ingredientes, vajilla, editor, pausa, primera persona y estaciones.

La compilación 10 distingue los locales con estantes, letreros y mesas, oculta copas cercanas a la cámara, agrega una acción por proximidad, refleja el tono de piel en el vestidor y anima el agua de la pileta. La mezcla de pasos distingue interiores y exterior. La televisión permite invitar a Luma.

---

## Archivo de versiones anteriores

# 0.4.2 · 8

- Ajustes de cámara y menús 4:3, ocultamiento de copas, vuelo por altura y descarga web del ZIP.

- Cuatro habitaciones transitables en un mismo espacio, patio, pileta y heladería. Las opciones de mapa ahora trazan recorridos.
- Portada animada con versión, ajustes y selección de cuatro partidas.
- Joystick configurable, carrera progresiva, cámara de seguimiento y modo de exploración.
- Doce objetos nuevos repartidos en dos páginas con miniaturas, edición y deshacer.
- Cinco programas de TV, retroiluminación, mariposas, nieve, rutinas opcionales y regalo.
- Formato v4 con nombres de dibujos por perfil, lectura de v2 y v3 y ZIP local.
- Exportaciones iOS y web desde GitHub Actions y comprobación gráfica separada.
