#!/usr/bin/env bash
# Corre todas las pruebas. Cada una usa su propio perfil, así que van en paralelo.
# JOBS=1 las corre de a una. Con nombres como argumentos corre solo esas.
set -eu
cd "$(dirname "$0")/.."
export engine="${GODOT:-godot}"
export base=$(mktemp -d)
trap 'rm -rf "$base"' EXIT
export logs="$PWD/qa/evidencia"
mkdir -p "$logs"
run_test() {
  local name=$1 profile=$2 limit=$3 code=0 pace=
  [[ $name = autonomia_test ]] && pace="--fixed-fps 60"
  local extra=
  # Estas cuentan muebles agregados desde cero.
  case $name in editor_test|casa_test|comprobar|mesada_test) extra=--sin-muebles;; esac
  mkdir -p "$profile"
  HOME="$profile" timeout "$limit" "$engine" --headless $pace -s "$name.gd" -- --perfil-vacio $extra > "$logs/$name.log" 2>&1 || code=$?
  if grep -Eq 'SCRIPT ERROR|FALLA |^ERROR:' "$logs/$name.log"; then code=1; fi
  echo "$name $code" | tee "$base/$name.estado"
}
migrate() {
  local version=$1 rev=363ad31 name=migrar_test
  if [[ "$version" = 15 ]]; then rev=2f417c6; name=partida15_test; fi
  local source_dir="$base/old$version"
  mkdir -p "$source_dir" "$base/profile$version"
  git archive "$rev" | tar -xC "$source_dir"
  cp qa/perfil.gd "$source_dir/"
  HOME="$base/profile$version" "$engine" --headless --path "$source_dir" --editor --import >"$base/import$version.log" 2>&1
  HOME="$base/profile$version" timeout 60 "$engine" --headless --path "$source_dir" -s perfil.gd -- "$version" >"$logs/perfil$version.log" 2>&1
  run_test "$name" "$base/profile$version" 60
}
job() {
  case $1 in
    migrar_test) migrate 5 || echo "$1 1" | tee "$base/$1.estado";;
    partida15_test) migrate 15 || echo "$1 1" | tee "$base/$1.estado";;
    oclusion_pantalla)
      local code=0
      HOME="$base/$1" LIBGL_ALWAYS_SOFTWARE=1 timeout 200 xvfb-run -a -s "-screen 0 1280x1000x24" "$engine" --rendering-method gl_compatibility --audio-driver Dummy --disable-render-loop -s oclusion_test.gd -- --perfil-vacio > "$logs/$1.log" 2>&1 || code=$?
      grep -Eq 'SCRIPT ERROR|FALLA |OMITIDO' "$logs/$1.log" && code=1
      echo "$1 $code" | tee "$base/$1.estado";;
    autonomia_test) run_test "$1" "$base/$1" 420;;
    *) run_test "$1" "$base/$1" 150;;
  esac
}
export -f run_test migrate job
all="autonomia_test interfaz_test amoblada_test cocina_test muebles_test restauracion_test migrar_test partida15_test cocinas_test oclusion_test hornallas_test heladera_test editor_test bebidas_test arquitectura_test lavadero_test mesada_test microondas_test entrada_test espejo_test dibujo_test camara_test recorrido_test televisores_test pera_test rueda_test build16_test casa_test expansion_test tarde_test vecino_test salon_test ambientes_test gente_test comercios_test plaza_test ciudad_test luces_test peatones_test cuerpos_test comprobar prueba recorrido"
command -v xvfb-run >/dev/null && all="$all oclusion_pantalla"
chosen="${*:-$all}"
printf '%s\n' $chosen | xargs -P "${JOBS:-$(nproc)}" -I{} bash -c 'job {}'
cat "$base"/*.estado | sort > "$logs/estado.txt"
[[ $(wc -l < "$logs/estado.txt") -eq $(wc -w <<<"$chosen") ]]
! grep -qv ' 0$' "$logs/estado.txt"
