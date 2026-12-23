#!/usr/bin/env bash
# Testes automáticos, sem janela e mais rápido que o tempo real. Cada cena roda em seu processo.
set -uo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/c/Jogos/ferramentas/godot/Godot_v4.8-stable_win64_console.exe}"
timeout 100 "$GODOT" --headless --path jogo --import > /dev/null 2>&1

testar() {
  local saida r
  saida=$(timeout 100 "$GODOT" --headless --path jogo --fixed-fps 120 "res://testes/$1" 2>&1)
  r=$?
  # Erro de script também reprova, mesmo que o teste termine.
  if grep -q 'SCRIPT ERROR\|Parse Error' <<< "$saida"; then r=1; fi
  grep -v 'Godot Engine\|Jolt Physics job\|CreateJob' <<< "$saida" | grep . | head -40
  return $r
}

pids=()
for cena in jogo/testes/teste_*.tscn; do
  testar "$(basename "$cena")" &
  pids+=($!)
done
falhou=0
for p in "${pids[@]}"; do wait "$p" || falhou=1; done
exit $falhou
