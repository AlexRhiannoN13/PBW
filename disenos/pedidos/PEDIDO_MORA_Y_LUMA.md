# Pedido para Astra: Mora y Luma

Modelá en Blender a Mora y a Luma siguiendo la lámina adjunta (mora_y_luma_oficial.png). Reemplaza cualquier diseño anterior. Son la protagonista y su perrita en un juego infantil hecho en Godot 4.5.1, que corre en Safari de iPhone. Los datos escritos en la lámina (texturas 4K, Godot 4.7) no valen: valen los de este pedido.

Entregá por etapas y esperá la aprobación de cada una:
1. Mora con el buzo violeta, esqueleto y expresiones.
2. Luma.
3. El resto de la ropa.

## Límites para el teléfono
| | Mora con un conjunto | Luma | Cada conjunto extra |
|---|---|---|---|
| Triángulos | hasta 30.000 | hasta 12.000 | hasta 6.000 |
| Texturas | una de 1024 para piel y cara, una de 1024 para ropa y pelo | una de 1024 | una de 512 |
| Materiales | hasta 4 | hasta 2 | 1 |
| Archivo .glb | hasta 5 MB | hasta 3 MB | hasta 1 MB |

- Sólo textura de color. Sin mapas de normales, de rugosidad ni de desplazamiento.
- Pelo en mechones gruesos modelados, no hebras ni tarjetas transparentes. El pelaje de Luma igual: mechones grandes y color pintado.
- Estilo de juguete suave, parecido al de la casa azul, para que convivan.
- Todo material hecho con nodos de Blender tiene que quedar horneado en la textura.

## Mora
- Medidas: 1,60 de alto con la cola de pelo. Pies en altura 0, centrada, mirando a +Z en el .glb (−Y en Blender). Escala y rotación aplicadas.
- Pose de descanso: brazos en A, como en la lámina.
- Un solo esqueleto, sin huesos de IK ni de control en el archivo final. Hasta 4 huesos por vértice. Nombres exactos:
  Cadera, Columna, Pecho, Cuello, Cabeza, Cola_1, Cola_2, Cola_3 (pelo),
  Hombro_I, Brazo_I, Antebrazo_I, Mano_I, Pierna_I, Pantorrilla_I, Pie_I, y lo mismo terminado en _D.
  I es la izquierda de Mora; D, su derecha.
- Mallas separadas con estos nombres: Cuerpo, Cabeza_piel, Ojos, Pestanas, Boca (dientes y lengua), Pelo, Cola_pelo, Colita_rosa, Buzo_violeta, Short_jean, Medias, Zapatillas_rosas, Mochila.
- El cuerpo va completo debajo de la ropa, con ropa interior tipo malla lisa pintada, porque Mora se cambia.
- Pelo y Cola_pelo aparte, para poder poner gorros.

### Expresiones (shape keys)
Feliz, Sorpresa, Curiosa, Triste, Enojada, Asombro, Guino, Parpadeo, Boca_abierta. La neutra es la base. Mismo nombre en todas las mallas de la cara que se muevan.

## Ropa (etapa 3)
Cada conjunto en su propio .glb, con el mismo esqueleto y la misma pose: jardinero, piloto amarillo con botas, vestido rosa, pijama de nubes, conjunto deportivo, campera de invierno con gorro y botas, bruja con sombrero y capa. El cuerpo no tiene que atravesar la ropa.

## Luma
- Perrita blanca y marrón con collar violeta y medalla dorada. De pie en cuatro patas, 0,62 de alto, mirando a +Z.
- Huesos: Cadera, Columna, Pecho, Cuello, Cabeza, Oreja_I, Oreja_D, Mandibula, Cola_1, Cola_2, y Pata_del_I, Codo_I, Mano_I, Pata_tras_I, Rodilla_I, Pie_I, con sus _D.
- Mallas: Luma, Ojos, Lengua, Collar.
- Shape keys: Feliz (ojos cerrados), Parpadeo, Boca_abierta.

## Animaciones
No hacen falta: las hace el juego. Si querés sumar alguna, que sea en el lugar, en bucle y a 30 cuadros: Quieta, Caminar, Correr, Saludar, Sentarse.

## Probar antes de entregar
1. Brazos adelante y al costado a 90°, codos y rodillas a 90°, piernas a 80°: la ropa y el cuerpo no se rompen ni se atraviesan.
2. Sentada en una silla y en el piso.
3. Ocultar toda la ropa: el cuerpo está completo.
4. Cada expresión por separado.
5. Volver a importar el .glb en un archivo vacío y revisar que se vea igual.

Entregá los .glb y, para cada uno, frente, costado, espalda y tres cuartos.
