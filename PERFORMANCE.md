# PBW 0.5.0 · compilación 10

La simulación sin pantalla de prueba.gd registró 117016637, 117016637 y 117016857 bytes de memoria estática del motor. Estas tres lecturas de Godot 4.8 en Linux no representan el consumo de iOS. Las capturas gráficas usan Mesa. Falta medir FPS, energía y temperatura en iPhone y iPad durante uso real.

---

## Archivo de versiones anteriores

# Rendimiento

Godot 4.8 en Linux, sin pantalla. Tres lecturas del monitor de memoria estática en la prueba de simulación tras agrupar geometría exterior dieron 94172262, 94172262 y 94172638 bytes. Son lecturas del motor sin renderizado. No incluyen el costo de Metal ni equivalen a la memoria residente del dispositivo.

En iPhone medir en Eco y Alta durante al menos 15 minutos, girando en jardín, mirando TV, abriendo el catálogo y cambiando de perfil. Registrar p95 y p99, cuadros por segundo, temperatura observada y memoria. Objetivos de 16,67 ms y 33,33 ms para 60 y 30 FPS. Casa → Más → Datos muestra métricas internas. Los objetivos aún no son mediciones físicas.
