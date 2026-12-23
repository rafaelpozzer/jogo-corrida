#!/usr/bin/env bash
# Gera build/web (sem threads) e build/corrida.apk (assinado com chave de teste).
# Uso: tools/exportar.sh [web|android]   sem argumento: os dois
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/c/Jogos/ferramentas/godot/Godot_v4.8-stable_win64_console.exe}"
ALVO="${1:-tudo}"
case "$ALVO" in web|android|tudo) ;; *) echo "Alvo inválido: $ALVO" >&2; exit 2;; esac
"$GODOT" --headless --path jogo --import
if [ "$ALVO" != android ]; then
  rm -rf build/web && mkdir -p build/web
  "$GODOT" --headless --path jogo --export-debug Web ../build/web/index.html
  test -s build/web/index.wasm
fi
if [ "$ALVO" != web ]; then
  mkdir -p build && rm -f build/corrida.apk
  "$GODOT" --headless --path jogo --export-debug Android ../build/corrida.apk
  test -s build/corrida.apk
fi
