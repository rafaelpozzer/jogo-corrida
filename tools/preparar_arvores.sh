#!/usr/bin/env bash
# Refaz as fotos das árvores. Antes, uma vez: node tools/baixar_polyhaven.mjs
set -euo pipefail
cd "$(dirname "$0")/.."
BLENDER="${BLENDER:-/c/Program Files/Blender Foundation/Blender 5.1/blender.exe}"
RAIZ="$(pwd -W 2>/dev/null || pwd)"
"$BLENDER" -b --factory-startup --python-exit-code 1 --python tools/blender/fotografar_arvores.py -- \
  "$RAIZ/arte/polyhaven" "$RAIZ/jogo/materiais/arvores" 2>&1 | grep -E 'ARVORE|PRONTO|Error|Traceback|File'
