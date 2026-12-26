# PBW 0.6.0 · compilación 11

Código de juego b75eaa2 en rama local mora-06. Se partió del ZIP 0.5.0. No se publicó en el repositorio público. El historial local es independiente. La exportación iOS es un proyecto Xcode y la web usa un único index.wasm.

---

## Historial

# PBW 0.5.0 · compilación 10

La base de juego es la rama mora-casa-04, revisión d400c7e. La rama mora-ciudad-05 contiene el primer recorrido en 97c3321 y la revisión gráfica y funcional 8bd273b. Las carpetas de evidencia no incluyen información personal de partidas. La distribución nativa requiere firma para instalación. Mantener separado el identificador de compilación de la versión interna del JSON.

---

## Archivo de versiones anteriores

# Continuidad

La base iOS proviene de mora-casa-03, revisión b12f21f604fd96e55e54456818186b18ce510a0c. La primera revisión jugable 0.4.0 de mora-casa-04 es 36a1b5dd61640fa088d617d6f7b31223af199df0. El prototipo anterior en Three.js fue una referencia, sin dependencia de su rasterizador.

Conservar el identificador com.redskystudios.pbw y probar migración antes de tocar los guardados. El archivo export_presets.cfg define número de versión y build. scripts/empaquetar.py --version genera el sello de portada durante CI. El empaquetador local admite la IPA sin firma 0.3.0 original, exige recursos nativos idénticos y conserva el ejecutable. Para cambiar motor, modelos, iconos o dependencias, reconstruir con las plantillas y Xcode.
