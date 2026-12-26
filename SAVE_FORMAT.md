# Persistencia

perfil.txt elige un índice 0–3. Cada uno usa mora4_N.json más .old. El slot 0 permite lectura de mora3.json y mora2.json y sus respaldos. La carga convierte las posiciones de cocina y living desde los orígenes anteriores. Los JSON originales se conservan. Los dibujos del slot 0 usan obra_ y arte.png, los demás perfilN_. No compartir esos archivos con el repositorio público.

El JSON contiene room, items, objects, mora, luma, held, look, favorite, art, added, rot, settings, care, weather y configuración de audio y ambiente. added guarda k, x, y, z, c y r. El orden de LIST y la paleta son parte del formato. Añadir al final o migrar los índices. No cambiar la escala física sin migrar las posiciones.

La escritura pasa por .new y rota el último JSON válido a .old. Para recuperar manualmente un respaldo, duplicar primero los documentos actuales y conservar el nombre exacto del JSON y los PNG. El ZIP incluye perfil y galería, sin restauración automatizada. Nunca usar las pruebas de corrupción con un perfil real.
