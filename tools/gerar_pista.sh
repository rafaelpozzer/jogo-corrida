#!/usr/bin/env bash
# Regera a pista cinza (malhas, colisões, dados) e o mapa docs/capturas/mapa_cinza.png.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/c/Jogos/ferramentas/godot/Godot_v4.8-stable_win64_console.exe}"
"$GODOT" --headless --path jogo --import > /dev/null 2>&1
timeout 100 "$GODOT" --headless --path jogo --script res://ferramentas/gerar_pista.gd
