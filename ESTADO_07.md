# ESTADO 07 · PBW 0.7.0 build 13

Copia local `7b71c7b` en la rama `mora-07`. No se tocó GitHub ni los ZIP originales. Godot 4.5.1.stable.official.f62fdbde1.

## Qué cambió

- `acciones.gd`: catálogo de comidas, bebidas y vecinas.
- `rueda.gd`: dos toques para comer y beber, comida de la mochila, bloqueo de doble consumo, reserva con devolución al cancelar, rueda de Nina, Leo y Sol (Saludar, Jugar, Charlar) y de Luma.
- `vecinos.gd`: al entrar a jugar, Nina sale de una casa en (22, 0, 14), pasa por la vereda, entra al súper, toma una pera, paga una sola vez y vuelve con una bolsa. Con lluvia el primer punto es el techo de la heladería. El inspector está en Datos.
- Un toque real sobre Luma, Nina, Leo o Sol abre la rueda. Las llamadas internas (`Acariciar`, recorridos) siguen caminando hasta el objeto.

## Pruebas (Linux, headless, perfil descartable)

| Prueba | Resultado |
|---|---|
| rueda_test.gd | OK. Entra, pera en dos toques, beber desde mochila, un solo consumo. |
| vecino_test.gd | OK. 2220 pasos de 0,05 s. Casa, pera, pago único, saludo sin duplicar, cancelar reserva, lluvia. |
| prueba.gd | PBW OK |
| comprobar.gd | MUNDO OK |
| tarde_test.gd | TARDE OK |
| recorrido.gd | CIUDAD OK |

No hay frame renderizado. OpenGL de este entorno no llega a 3.3 y GLES se cae. No se midió FPS ni se abrió Safari.

## Por requisito

| Requisito | Estado |
|---|---|
| Rueda de Mora, dos toques, mochila, anti doble consumo | Probado en headless. Sin iPhone, sin vertical, sin primera persona. |
| Rueda de vecina y memoria de saludo | Probado en headless. Sin ilustraciones. |
| Tarde de Nina (casa, súper, pago, vuelta) | Probado en simulación. Una sola vecina, una pera, el súper de 0.6. |
| Lluvia | Solo cambia el primer destino. No abre paraguas ni busca techo a mitad de camino. |
| Cola y cancelación | Reserva y devolución probadas. La cola visible es un número, no se cancela desde un dibujo. |
| Ciudad x3, 6 manzanas, 20–30 casas, 40–60 habitantes | Pendiente. No se redistribuyó el trazado. |
| Interfaz nueva, mapa, pausa, mochila ilustrada | Pendiente. Sigue la UI de 0.6. |
| Súper con filas, dos cajas, reposición | Pendiente. Nina usa la planta actual. |
| Heladería, fútbol, bici, dron, audio por zona | Pendiente. Lo de 0.6 sigue. |
| Migración 0.6 y caché web | No se volvió a ejecutar en esta sesión. Los scripts siguen. |
| iOS | Bloqueado. Acá no hay Xcode. |
| 60 FPS en iPhone 17 Pro Max | Sin medición. |

## Retomar

El siguiente corte útil es la rueda de góndola, carrito y caja, reusando `vida.gd`, sin dibujar otra ciudad. Después, un segundo vecino con otra lista.
