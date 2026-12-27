#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export XDG_DATA_HOME="$(mktemp -d)"
run_test(){
  local log="$(mktemp)"
  local extra=
  case $1 in comprobar|casa_test) extra=--sin-muebles;; esac
  timeout 130 "${GODOT:-godot}" --headless -s "$1.gd" -- --perfil-vacio $extra 2>&1 | tee "$log"
  if grep -Eq 'SCRIPT ERROR|ERROR:|Assertion failed' "$log"; then exit 1; fi
  grep -q "$2" "$log"
}
run_test prueba 'PBW OK'
run_test restaurar 'PBW guardado 1'
for pair in 'comprobar:MUNDO OK' 'recorrido:CIUDAD OK' 'scripts/perfiles:Perfil OK 3' 'tarde_test:TARDE OK' 'casa_test:PATIO Y COCINA OK'; do
  export XDG_DATA_HOME="$(mktemp -d)"
  run_test "${pair%:*}" "${pair#*:}"
done
if [[ -n "${BASE_05:-}" ]]; then
  export XDG_DATA_HOME="$(mktemp -d)"
  (cd "$BASE_05"; run_test prueba 'PBW OK')
  run_test migrar_test 'MIGRACION OK'
fi
