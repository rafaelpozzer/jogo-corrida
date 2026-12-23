#!/usr/bin/env bash
# Abre o jogo, tira capturas e mede fps, draw calls e triângulos nos dois renderizadores.
# Com nomes de fotos (tools/capturar.sh frente,curva) tira só essas e não atualiza as medidas.
# METODOS=mobile (ou gl_compatibility) roda só um deles.
# Rodam um de cada vez: ao mesmo tempo, um estragaria a medição do outro.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/c/Jogos/ferramentas/godot/Godot_v4.8-stable_win64_console.exe}"
DESTINO="$(pwd -W 2>/dev/null || pwd)/docs/capturas"
for metodo in ${METODOS:-mobile gl_compatibility}; do
  timeout 110 "$GODOT" --path jogo --rendering-method "$metodo" --resolution 1280x720 -- "--captura=$DESTINO" "--fotos=${1:-}"
done
