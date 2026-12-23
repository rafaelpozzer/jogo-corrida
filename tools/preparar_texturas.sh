#!/usr/bin/env bash
# Adapta asfalto e grama e desenha os letreiros. Antes, uma vez: node tools/baixar_polyhaven.mjs
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/c/Jogos/ferramentas/godot/Godot_v4.8-stable_win64_console.exe}"
timeout 60 "$GODOT" --path jogo --rendering-method gl_compatibility --script res://ferramentas/preparar_texturas.gd
