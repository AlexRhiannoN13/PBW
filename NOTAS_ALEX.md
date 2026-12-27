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
