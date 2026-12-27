#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
engine="${GODOT:-godot}"
base=$(mktemp -d)
logs="$PWD/qa/evidencia"
mkdir -p "$logs"
: > "$logs/estado.txt"
run_test() {
  local name=$1 profile=$2 limit=$3 code=0
  mkdir -p "$profile"
  HOME="$profile" timeout "$limit" "$engine" --headless -s "$name.gd" -- --perfil-vacio > "$logs/$name.log" 2>&1 || code=$?
  if grep -Eq 'SCRIPT ERROR|FALLA |^ERROR:' "$logs/$name.log"; then code=1; fi
  echo "$name $code" | tee -a "$logs/estado.txt"
}
for name in hornallas_test heladera_test editor_test bebidas_test arquitectura_test lavadero_test mesada_test microondas_test entrada_test espejo_test dibujo_test camara_test recorrido_test televisores_test pera_test rueda_test build16_test casa_test expansion_test tarde_test vecino_test comprobar prueba; do
  run_test "$name" "$base/$name" 105
done
for version in 5 15; do
  rev=363ad31
  name=migrar_test
  if [[ "$version" = 15 ]]; then rev=2f417c6; name=partida15_test; fi
  source_dir="$base/old$version"
  mkdir -p "$source_dir" "$base/profile$version"
  git archive "$rev" | tar -xC "$source_dir"
  cp qa/perfil.gd "$source_dir/"
  HOME="$base/profile$version" "$engine" --headless --path "$source_dir" --editor --import >"$base/import$version.log" 2>&1
  HOME="$base/profile$version" timeout 35 "$engine" --headless --path "$source_dir" -s perfil.gd -- "$version" >"$logs/perfil$version.log" 2>&1
  run_test "$name" "$base/profile$version" 45
done
run_test autonomia_test "$base/auto" 350
! grep -qv ' 0$' "$logs/estado.txt"
