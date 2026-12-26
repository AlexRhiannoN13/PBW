# PBW 0.5.0 · compilación 10

Cada perfil N escribe mora5_N.json y conserva una copia .old. Se mantiene el número de esquema interno 4. La lectura busca primero el nuevo archivo y su copia, después mora4_N.json y su copia. El perfil cero admite además los formatos anteriores. No se reescribe el JSON 0.4.2. Los dibujos siguen compartiendo la carpeta del perfil, por lo que conviene respaldar los documentos completos.

city contiene season, pet, umbrella, cart, bag, basket, stock, skin, hair, eyes, mix, meal, plate y paid. El destino de cada compra se calcula por categoría. La animación de escaneo y los temporizadores son transitorios. Si se interrumpe el cobro, volver a tocar Caja. Los ingredientes elegidos quedan disponibles para volver a cocinar.

---

## Archivo de versiones anteriores

# Persistencia

perfil.txt elige un índice 0–3. Cada uno usa mora4_N.json más .old. El slot 0 permite lectura de mora3.json y mora2.json y sus respaldos. La carga convierte las posiciones de cocina y living desde los orígenes anteriores. Los JSON originales se conservan. Los dibujos del slot 0 usan obra_ y arte.png, los demás perfilN_. No compartir esos archivos con el repositorio público.

El JSON contiene room, items, objects, mora, luma, held, look, favorite, art, added, rot, settings, care, weather y configuración de audio y ambiente. added guarda k, x, y, z, c y r. El orden de LIST y la paleta son parte del formato. Añadir al final o migrar los índices. No cambiar la escala física sin migrar las posiciones.

La escritura pasa por .new y rota el último JSON válido a .old. Para recuperar manualmente un respaldo, duplicar primero los documentos actuales y conservar el nombre exacto del JSON y los PNG. El ZIP incluye perfil y galería, sin restauración automatizada. Nunca usar las pruebas de corrupción con un perfil real.
