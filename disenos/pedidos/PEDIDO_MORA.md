# Pedido para Astra: Mora, la protagonista

Modelá en Blender a Mora, una nena de unos 6 años, protagonista de un juego infantil. Estilo de juguete suave, como el de la casa azul. Se adjunta la lámina mora_referencia.png: arriba, el diseño oficial; abajo, el modelo actual, sólo para proporciones.

## Cómo es
- Cabeza grande y redonda, cachetes rosados con pecas, nariz chiquita, sonrisa abierta con dientes.
- Ojos grandes marrones con brillo y pestañas.
- Pelo castaño largo y ondulado con volumen, rodete despeinado arriba y flores rosas y una blanca a un costado.
- Buzo rosa con capucha y estrella amarilla, short de jean con dobladillo, medias blancas, zapatillas violetas.
- Edad y ropa de nena, simpática y expresiva.

## Medidas (1 unidad = 1 metro)
- Alto total con rodete: 1,85. Ancho máximo con pelo: 1,30.
- Las proporciones son las del diseño oficial: piernas más largas y finas y cabeza algo más chica que en el modelo actual. Mantener sólo el alto total.
- Pies apoyados en altura 0, centrada, mirando a +Z en el .glb (−Y en Blender).
- Postura: de pie, brazos caídos y apenas separados del cuerpo, piernas rectas.

## Piezas separadas (lo más importante)
El juego la anima girando cada pieza desde su articulación. Sin esqueleto. Cada objeto va con este nombre exacto y con su punto de origen en la articulación:

Las alturas son del modelo actual, como guía. Si con las proporciones nuevas la cadera, el cuello o los hombros quedan a otra altura, poné el origen en la articulación real y anotá los valores.

| Objeto | Origen (altura · costado) | Qué incluye |
|---|---|---|
| Cadera | 0,505 · 0 | Objeto vacío, padre de todo |
| Torso | 0,505 · 0 | Cuerpo simple, liso, sin buzo |
| Buzo | 0,505 · 0 | Buzo con capucha y estrella, sin mangas |
| Short | 0,505 · 0 | Cintura del short |
| Cabeza | 1,16 · 0 | Objeto vacío, padre de las piezas de la cabeza |
| Cara | 1,16 · 0 | Cabeza, orejas, nariz, cachetes, sin ojos ni boca |
| Ojos | 1,16 · 0 | Los dos ojos con pestañas |
| Cejas | 1,16 · 0 | Las dos cejas |
| Boca_sonrisa, Boca_abierta, Boca_triste, Boca_cerrada | 1,16 · 0 | Cuatro bocas en el mismo lugar |
| Peinado | 1,16 · 0 | Todo el pelo menos el rodete |
| Rodete | 1,16 · 0 | Aparte, para poder poner gorros |
| Flores | 1,16 · 0 | Aparte |
| Brazo_I, Brazo_D | 0,76 · 0,19 | Hombro a codo, piel |
| Manga_I, Manga_D | 0,76 · 0,19 | Manga del buzo hasta el codo |
| Antebrazo_I, Antebrazo_D | en el codo | Codo a mano, con dedos simples |
| Puño_I, Puño_D | en el codo | Parte de abajo de la manga |
| Pierna_I, Pierna_D | 0,505 · 0,10 | Cadera a rodilla, piel |
| Pernera_I, Pernera_D | 0,505 · 0,10 | Pierna del short |
| Pantorrilla_I, Pantorrilla_D | en la rodilla | Rodilla a tobillo con media |
| Zapatilla_I, Zapatilla_D | en la rodilla | Zapatilla |

- Antebrazo, puño: hijos del brazo. Pantorrilla, zapatilla: hijos de la pierna. Brazos, piernas, torso y cabeza: hijos de Cadera.
- I es la izquierda de Mora; D, su derecha.
- En hombros, codos, caderas y rodillas, las piezas terminan redondeadas y se meten una dentro de la otra, para que no se abra un hueco al doblar.
- La piel tiene que estar completa debajo de la ropa, porque Mora se cambia.

## Límites
- Hasta 30.000 triángulos en total. La mitad puede ser para cara y pelo.
- Colores por vértice, como en la casa, sin texturas. Hasta 4 materiales: Mate, Piel, Pelo, Ojos.
- Escala y rotación aplicadas, normales suaves, sin luces, cámara, piso ni fondo.
- Entregar Mora_Personaje.glb, de menos de 3 MB, y cuatro imágenes: frente, costado, espalda y tres cuartos.

## Antes de entregar, probar
1. Girar brazos 90° adelante y al costado, codos 90°, piernas 80° adelante y rodillas 90°: no se abren huecos.
2. Ocultar Buzo, mangas, puños y short: no faltan partes del cuerpo.
3. Ocultar Rodete: la cabeza queda cerrada.
