#!/usr/bin/env bash
# Refaz todos os sons a partir de jogo/ferramentas/gerar_sons.gd (cerca de 1 min).
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/c/Jogos/ferramentas/godot/Godot_v4.8-stable_win64_console.exe}"
"$GODOT" --headless --path jogo --script res://ferramentas/gerar_sons.gd
