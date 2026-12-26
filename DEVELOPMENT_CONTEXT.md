# Continuidad

La base iOS proviene de mora-casa-03, revisión b12f21f604fd96e55e54456818186b18ce510a0c. La primera revisión jugable 0.4.0 de mora-casa-04 es 36a1b5dd61640fa088d617d6f7b31223af199df0. El prototipo anterior en Three.js fue una referencia, sin dependencia de su rasterizador.

Conservar el identificador com.redskystudios.pbw y probar migración antes de tocar los guardados. El archivo export_presets.cfg define número de versión y build. scripts/empaquetar.py --version genera el sello de portada durante CI. El empaquetador local admite la IPA sin firma 0.3.0 original, exige recursos nativos idénticos y conserva el ejecutable. Para cambiar motor, modelos, iconos o dependencias, reconstruir con las plantillas y Xcode.
