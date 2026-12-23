#!/usr/bin/env bash
# Refaz o carro do jogo a partir do modelo original (cerca de 10 s).
set -euo pipefail
cd "$(dirname "$0")/.."
BLENDER="${BLENDER:-/c/Program Files/Blender Foundation/Blender 5.1/blender.exe}"
RAIZ="$(pwd -W 2>/dev/null || pwd)"
"$BLENDER" -b --factory-startup --python-exit-code 1 --python tools/blender/preparar_milano95.py -- \
  "$RAIZ/arte/carros/milano95/original.glb" "$RAIZ/jogo/carros/milano95" 2>&1 | grep -E 'PECA|MEDIDAS|VOLANTE|PRONTO|Error|Traceback|File|sem destino'
# Malhas leves dos adversários, feitas a partir do carro pronto.
GODOT="${GODOT:-/c/Jogos/ferramentas/godot/Godot_v4.8-stable_win64_console.exe}"
"$GODOT" --headless --path jogo --import > /dev/null 2>&1
"$GODOT" --headless --path jogo --script res://ferramentas/gerar_adversario.gd 2>&1 | grep -E 'longe|sombra|ERROR'
