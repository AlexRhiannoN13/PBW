# Notas de Alex después de jugar

Lista viva. "Pedido" es lo que dijo Alex. "Hoy" es lo que hay en el código. "Idea" es una propuesta sin aprobar.

## Build 18

### Aprobado por Alex
- Cocinar con gestos: "espectacular". Conservar esa forma de jugar y ese dibujo al ampliar recetas.

### 1. Pizza en porciones
- Pedido: pizza grande; al cortarla, que Mora agarre de a una porción triangular. No cuatro pizzetas.
- Hoy: `vida.gd` (`refresh`) dibuja cuatro discos separados en el plato. Al comer (`eating`) desaparece un disco por mordisco.
- Idea: una pizza entera de seis porciones con borde, salsa y queso. Cada toque separa una, el queso se estira, Mora la lleva a la boca y queda el hueco. Las porciones que sobran se guardan.
- Cuidar: `tarde.gd` sirve `meal` con dos unidades y el microondas usa el mismo plato. Las partidas guardadas con pizza servida tienen que seguir abriendo.

### 2. Cocina nueva
- Pedido: todos los equipos contra la pared del fondo. Más acá, una isla grande con mesada tipo barra y banquetas, y una mesa grande con sillas. Con animaciones.
- Hoy: heladera y tres mesadas van al fondo; horno a la derecha y microondas adelante. Isla chica sin banquetas, mesa de 2,05 × 1,28 con dos sillas.
- Idea: mesada corrida de pared a pared con alacenas arriba. Banquetas donde Mora se siente a mirar o desayunar. Mesa para seis, con Luma y las visitas.
- Cuidar: los lugares de uso (`city.sections`), las cocinas ya reacomodadas en partidas guardadas y los accesos.

### 3. Baño
- Pedido: es muy grande.
- Hoy: 12 × 16 con bañera, tocador y pocos muebles.
- Idea: dividirlo. Baño más chico y, con el resto, un vestidor o spa con ducha y espejo grande.

### 4. Lavadero
- Pedido: mismo problema de espacio.
- Hoy: 12 × 16, con lavarropas al fondo.
- Idea: lavadero contra el fondo y, adelante, taller de arte o rincón de Luma.

### 5. Segundo piso
- Pedido: creatividad para aprovechar la superficie con más habitaciones.
- Hoy: 48 × 16 en dos ambientes de 24 × 16 (playroom y gimnasio), con una sola pared divisoria.
- Idea: playroom, sala de cine, taller de arte, cuarto de música y baile, gimnasio y cuarto de huéspedes, unidos por un pasillo.
- Cuidar: escalera, reja, ventanales, `solids` y navegación de la planta alta, muebles que ya haya puesto Mora arriba.

### 6. Todo con el estilo de cocinar
- Pedido: el minijuego de cocina es "divertidísimo". Ese mismo estilo para todos los platos y también para lavar, bañarse, ordenar, gimnasio, playroom, dormir, la compu y la tele.
- Hoy: `cocina.gd` resuelve los gestos, pero depende de la receta en curso (`afternoon.d`).
- Idea: que el motor reciba cualquier tarea con sus pasos, así una tarea nueva es sólo una lista.

### 7. Playroom y gimnasio (amplía el punto 5)
- Pedido: no achicar la planta alta; aprovecharla con algunas divisiones y rellenar los espacios.
- Playroom: tele al fondo y, adelante, pool, maquinitas estilo fichines, pinball y ping pong.
- Gimnasio: más chico, con espejos que reflejen.

### 8. Baño y lavadero más chicos (confirma 3 y 4)
- Pedido: achicar los dos. Alex va a pensar qué poner en el espacio que se libera: no decidirlo por él.

### 9. Terminación
- Cocina: "fundamental" llevar todo al fondo y hacer un decorado soberbio.
- Amueblar con más detalle toda la casa.
- Mejorar las animaciones de Mora.

### 10. Planta alta: parque de diversiones privado
Regla de Alex: "Que nada sea simplemente decorativo. Que cada objeto tenga un propósito."

| Sala | Qué se hace |
|---|---|
| Playroom gigante | Pool, ping pong, metegol, pinball, fichines, consolas, sillones, tele con Ambilight. Todo jugable |
| Cine privado | Hacer pochoclos, elegir película, apagar las luces, acomodarse, mirar cortos animados |
| Taller creativo | Pintar cuadros, cerámica, pulseras, diseñar ropa, decoraciones para poner en la casa |
| Música y baile | Piano, batería, guitarra, karaoke, luces de colores, minijuegos de ritmo |
| Gimnasio | Espejos funcionales, cinta, bici fija, pesas, yoga, coordinación |
| Biblioteca y observatorio | Libros ilustrados, cuentos interactivos, rompecabezas, telescopio con planetas y constelaciones |
| Vestidor y moda | Diseñar conjuntos, combinar, peinarse, accesorios, desfiles |
| Invernadero | Plantar, regar, cosechar frutas y verduras, usarlas en la cocina |
| Terraza panorámica | Hamacas, sillones, plantas, luces, mirar el atardecer |

Conexiones pedidas:
- Frutillas del invernadero, torta en la cocina, lavar los utensilios, invitar amigos, fiesta arriba con música, película al final.
- Cuadro pintado en el taller, colgado en el dormitorio.
- Remera diseñada, que Mora después usa.

Tandas:
1. Cocina, pizza, tareas de la casa con gestos, playroom y gimnasio.
2. Invernadero y torta (primer circuito completo), cine con pochoclos, música y baile.
3. Taller y vestidor (cuadro y remera que se usan en la casa).
4. Biblioteca, observatorio, terraza y fiesta con amigos.

### Orden propuesto
1. Pizza en porciones.
2. Cocina.
3. Segundo piso.
4. Baño y lavadero juntos: los dos se resuelven dividiendo ambientes.

Las divisiones nuevas tienen que salir de una sola regla para paredes, puertas, oclusión, navegación y guardado, sin casos sueltos por habitación.

## 11. Prompt de Alex: finalización de la casa y "Un barrio vivo" (27/12/2026)

Reparto que decidí: vestidor delante del baño, taller delante del lavadero, cine arriba separado del playroom, música en el estudio de baile, terraza con biblioteca y telescopio sobre el lavadero, invernadero en el jardín junto a la cocina.

Orden: A) casa completa. B) vecinos autónomos y amistades. C) súper, cafetería y heladería. D) plaza, veterinaria, casas de vecinos y calles.

Texto completo:

> PBW — Finalización de la casa y expansión: Un barrio vivo
> 
> Continuá desde la versión más reciente de tu rama, conservando todas las mejoras, mecánicas, animaciones y dirección artística alcanzadas. No retrocedas ni modifiques la rama casa-integral.
> 
> 1. Completar la casa
> 
> Terminá la tanda actual y aprovechá las dos salas libres. Completá los ambientes pendientes, distribuyéndolos inteligentemente sin sacrificar la circulación:
> 
> * Invernadero interactivo con plantación, riego, crecimiento y cuidado de plantas.
> * Cine privado con preparación de pochoclos, selección de películas, iluminación ambiental y asientos.
> * Estudio musical con instrumentos realmente interactivos.
> * Taller creativo, biblioteca, vestidor y terraza.
> * Rediseño de las interfaces de la televisión y la computadora con el nuevo lenguaje visual.
> 
> Mantené la profundidad de interacción conseguida con la cocina. No quiero muebles que solamente sean decorativos: cada actividad debe ofrecer una experiencia divertida.
> 
> 2. Un barrio vivo
> 
> Llevá al exterior el mismo nivel de calidad visual, detalle, interacción y personalidad alcanzado dentro de la casa.
> 
> Que Mora salga de su casa y encuentre un mundo que ya está viviendo.
> 
> Calles y veredas
> 
> Rediseñá profundamente el entorno urbano:
> 
> * Veredas amplias, variadas y detalladas.
> * Árboles, jardines, flores, bancos, faroles, papeleras y señalización.
> * Cruces peatonales y accesos naturales a los establecimientos.
> * Vecinos caminando, conversando, paseando mascotas y realizando sus actividades.
> * Fachadas diferenciadas, escaparates, cartelería y decoración exterior.
> * Iluminación y comportamiento ambiental vinculados al horario, clima y estaciones.
> 
> El barrio debe sentirse acogedor, alegre, divertido y lleno de vida.
> 
> Supermercado
> 
> Convertí el supermercado en un establecimiento grande, organizado, funcional y realmente vivo.
> 
> * Entrada frontal amplia, carritos y canastos utilizables.
> * Góndolas diferenciadas físicamente, con productos reconocibles y señalización visual por categorías.
> * Verdulería, frutas, panadería, lácteos refrigerados, bebidas, congelados, golosinas, limpieza, higiene, ropa y electrodomésticos.
> * Evitar pasillos idénticos y productos genéricos repetidos.
> * Varios cajeros atendiendo simultáneamente.
> * Filas dinámicas de clientes en las cajas.
> * Clientes autónomos recorriendo góndolas, seleccionando productos, llenando carritos, esperando y pagando.
> * Empleados reponiendo mercadería y atendiendo consultas.
> * Mora debe poder recorrer libremente el establecimiento, elegir productos, colocarlos en su carrito, seleccionar una caja, esperar su turno y pagar.
> * Incorporar animaciones de escaneo, embolsado y entrega de compras.
> * Integrar las compras con el inventario, almacenamiento y recetas existentes.
> 
> Comprar tiene que ser una actividad divertida, no simplemente seleccionar elementos de un menú.
> 
> Cafetería
> 
> Creá una cafetería acogedora, con mesas interiores y exteriores, mostrador, vitrinas y personal.
> 
> * Clientes entrando, haciendo pedidos, sentándose, conversando y consumiendo.
> * Preparación animada de bebidas y alimentos.
> * Café, chocolate, jugos, tortas, medialunas y otros productos.
> * Mora puede elegir, pedir, pagar, sentarse, consumir y compartir una merienda con sus amistades.
> * Animaciones naturales de beber y comer, con reducción progresiva del contenido.
> 
> Heladería
> 
> Ampliá y detallá la heladería existente.
> 
> * Vitrinas con sabores visualmente diferenciados.
> * Cucuruchos, vasitos, combinaciones y diferentes tamaños.
> * Preparación animada de pedidos.
> * Clientes esperando, comprando y tomando helado.
> * Mesas, sillas y espacios exteriores.
> * Mora puede consumir allí, llevar su helado o compartir una salida con amigos.
> 
> Plaza
> 
> Ampliá considerablemente la plaza. Debe convertirse en uno de los principales puntos de encuentro del barrio.
> 
> * Vegetación abundante, caminos, jardines, fuentes y zonas de descanso.
> * Toboganes, hamacas, subibajas, trepadores y juegos infantiles funcionales.
> * Sectores deportivos, espacios para bicicletas y actividades grupales.
> * Familias paseando, niños jugando, vecinos conversando y mascotas acompañando a sus dueños.
> * Posibilidad de conocer amistades y jugar con ellas.
> * Eventos comunitarios y actividades que varíen según el horario.
> 
> No quiero una plaza vacía con objetos estáticos: quiero una plaza donde siempre esté pasando algo.
> 
> Veterinaria
> 
> Desarrollá una veterinaria funcional y detallada.
> 
> * Recepción, sala de espera, consultorios y personal.
> * Vecinos llegando con sus mascotas.
> * Revisiones, pesaje, cuidado, alimentación y tratamientos infantiles simplificados.
> * Compra de accesorios, alimentos y juguetes.
> * Sistema de adopción y rescate con pequeñas historias.
> * Posibilidad de nombrar, cuidar y desarrollar vínculos con las mascotas adoptadas.
> 
> Casas de vecinos
> 
> Construí diferentes hogares visitables, evitando repetir la misma distribución y decoración.
> 
> Cada hogar debe tener:
> 
> * Arquitectura y personalidad propias.
> * Familias o personajes residentes.
> * Muebles y ambientes funcionales.
> * Rutinas domésticas.
> * Gustos, actividades y horarios particulares.
> * Posibilidad de recibir visitas de Mora e invitarla a compartir actividades.
> 
> Los vecinos también deben poder visitar la casa de Mora.
> 
> 3. Personajes autónomos y simulación social
> 
> Este sistema es fundamental para toda la expansión.
> 
> Cada personaje debe tener nombre, personalidad, gustos, hogar, relaciones y rutinas propias.
> 
> Los personajes deben poder:
> 
> * Despertarse, salir de casa y desplazarse por el barrio.
> * Comprar en el supermercado.
> * Visitar cafeterías y heladerías.
> * Sentarse, comer, beber y conversar.
> * Pasear mascotas.
> * Visitar amigos y familiares.
> * Jugar en la plaza.
> * Regresar a sus hogares y descansar.
> 
> No deben existir únicamente para reaccionar a Mora. Deben desarrollar sus propias actividades e interactuar entre ellos.
> 
> Implementá navegación, reservas de espacios y objetos, gestión de filas y estados de comportamiento para evitar superposiciones, bloqueos y movimientos absurdos.
> 
> 4. Amistades y relaciones
> 
> Implementá un sistema persistente de relaciones:
> 
> * Desconocidos.
> * Conocidos.
> * Amigos.
> * Mejores amigos.
> 
> Los vínculos deben evolucionar naturalmente mediante conversaciones, juegos, visitas, regalos, meriendas y experiencias compartidas.
> 
> Mora debe poder invitar amigos a su casa, visitar sus hogares, jugar a los minijuegos con ellos, compartir comidas y participar en cumpleaños, fiestas y encuentros comunitarios.
> 
> Diseñá una interfaz visual de amistades con retratos, nombres, gustos y nivel de relación, coherente con la nueva estética.
> 
> Que sea un sistema positivo, infantil y divertido, sin penalizaciones agresivas ni obligaciones constantes.
> 
> 5. Calidad visual y técnica
> 
> * Conservá la identidad artística actual.
> * Mejorá geometría, materiales, iluminación, decoración y animaciones.
> * Aplicá el sistema inteligente de oclusión en todos los nuevos ambientes.
> * Priorizá controles táctiles cómodos y animaciones fluidas.
> * Utilizá carga inteligente de escenarios, niveles de detalle y simulación simplificada para personajes alejados.
> * Conservá la persistencia de partidas, inventarios, decoración, amistades y progreso.
> * Evitá regresiones en la casa y sus minijuegos.
> * Priorizá mantener el objetivo de 60 FPS en el iPhone sin sacrificar innecesariamente la calidad visual.
> 
> 6. Ejecución y entrega
> 
> Trabajá autónomamente por tandas, con commits verificables y puntos de recuperación. No te detengas después de elaborar un plan: implementá, probá, corregí y continuá.
> 
> Realizá pruebas automáticas y visuales de las actividades, navegación, filas, compras, relaciones, persistencia y comportamiento autónomo.
> 
> Si detectás problemas de jugabilidad, corregilos como hiciste con el metegol. No adaptes los tests simplemente para ocultar errores.
> 
> Entregá el proyecto editable, exportación web, capturas reales, registro de cambios y listado transparente de funcionalidades terminadas, pendientes y pruebas que requieren el iPhone físico.
> 
> Objetivo final: que El mundo de Mora deje de sentirse como una colección de escenarios y se convierta en un auténtico mundo de vida, exploración, amistad y diversión.

## 12. Pedido de Alex: la ciudad viva (27/12/2026, sobre el build 21)

> Está hermoso, la forma de hacer amistad, detalle cuando está viendo el cine la parte de adelante que apunte a la pantalla para darle realismo, las veredas mucho más amplias en el café puestos de mesa afuera como una cafetería real, detalles en los comwrcios, las personas en la ciudad mucho más vivas, con vida propia, con sus rutinas y que sean diferentes interactúen entre ellas, ver a dos amigos juntos compartiendo un café o un helado charlando en las mesas d la vereda, adentro una fila comprando helados, el vendedor preparando los helados, la plaza más grande y más viva, con más cosas de plaza, personas paseando mascotas con sus correas otros jugando con una pelota, gente andando en lagunera bicis monopatín, tratar de darle aunque sean básicas formas de casas, preparar 5 modelos diferentes de casas e ir intercalando así no se repiten, poder caminar por la vereda y sentir la vida de la ciudad, en el veterinario pueden está esperando sentados a que los atiendan con sus mascotas, que se pueda comprar en cada negocio lo relacionado al negocio, veterinaria juguetes accesorios de mascotas, heladería todo lo correspondiente pedir helados, el comprar sea interactivo y divertido pedir los helados y ver cooo te va poniendo cada gusto, los diseños de personajes más animados estilo a la referencia que te había mandado, estuve viendo que se puede diseñar diseños separado del juego armar una carpeta con diseños de casas y personajes, después que tengamos varios diseños renderizarlos en 3D y luego implementarlos en el juego, luces en la calle en comercios, sonido de ambiente, murmullos de las charlas risas juegos, se escuche, vamos a darle mucha vida que ya después tengo una idea de el tema de carpetas con imágenes como diseños y realizarlos 3D después para implementarlos, arranca con todo esto que te dije

### Forma de trabajo que quiere Alex más adelante

Dirección artística (Alex diseña personajes, casas, comercios, ropa) → modelos 3D con Meshy o Tripo → biblioteca de recursos reutilizable en carpetas → integración y desarrollo → pruebas. «Este método vamos a empezar a implementar, por ahora terminá todo lo que tenés pendiente».

### Diseños oficiales que mandó Alex (27/12)

- Las nueve láminas: «Exactamente esas imágenes vamos a tener de referencia para el restyling de diseños». «Sepáralas de forma individual los cuadros, los diseños guardá en forma limpia con fondo gris para que resalte, para después implementar los que son en 2D más fácil y los personajes y demás los hacés 3D».
- La rueda con Mora en el centro (lámina 4): «Amo este diseño de Mora, ese menú y esos botones alrededor, eso lo quiero igual, es hora de implementar el diseño avanzado».
- `disenos/3d/casas/vecinos`: cinco casas «para que las renderices en 3D y las implementes de forma aleatoria a los vecinos».
- `disenos/3d/negocios`: cafetería, súper, veterinaria y heladería.
- `disenos/3d/casas/mora`: cuatro diseños «para implementar en la casa de Mora» (dos de frente, uno de atrás con pileta y galería, uno en esquina).

### Lámina definitiva de Mora y Luma (27/12)

- Manda `disenos/referencias/mora_y_luma_oficial.png`: «Este vamos a renderizarlos». Mora con cola alta, buzo violeta con estrella y zapatillas rosas. Luma es una perrita: en el juego hoy es una gatita.
- Astra modela en Blender. Encargo en `disenos/pedidos/PEDIDO_MORA_Y_LUMA.md`.
- Al integrarla: esqueleto movido por las mismas poses de hoy (`limbs` de amiga.gd), y cambiar cuerpo, sonidos y textos de Luma.
- Hecho en el build 24: Mora, Luma y los siete conjuntos de Astra integrados.

### Para la próxima tanda (27/12)

- «Anótate, implementar luces reales en la calle y dentro de los establecimientos, que las ventanas tengan vidrio y permitan ver a través de ellas en negocios y casas».
- «El cielo […] trabaja a fondo con el cielo, de noche estrellas, luna, amanecer atardecer, sol nubes, texturas».
- «reforzá la inteligencia de los peatones, la fuente de la plaza», «pulir detalles, las luces en el súper, los diseños más realistas de las góndolas, más luces dentro de los locales».
- Alex va a generar cientos de imágenes con Astra 6.3 y renderizarlas. Cuando estén, se suman al juego.
- Hecho en el build 25: luces, vidrios, cielo, góndolas, fuente y peatones. Falta sumar las imágenes de Astra 6.3.

### Transparencias (28/12)

- «Pequeñas oclusiones de objetos que están mal e innecesarias»: laguna, mantel, cancha, heladería y cama. Corregido en el build 26 con una regla general.
