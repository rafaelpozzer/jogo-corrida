# Estado do projeto

Atualizado em 2026-12-23. Máximo de 80 linhas; reescrever, não acumular.

**Fase atual:** 2 (Fatia bonita), aprovada em 2026-12-23. Fases 0 e 1 concluídas.
Versão 0.1.2: o Milano 95 substitui o carro de blocos; tela de créditos no menu.
Pasta oficial: `C:\Jogos\corrida`.

## O que funciona

- Hatch iniciante: 0–100 em 12,0 s, 100–0 em 43 m, 168 km/h, 0,86 g. Dados em `jogo/dados/carros/`.
- Física em `jogo/scripts/carro/`: `roda.gd` (suspensão e pneu), `transmissao.gd`, `assistencias.gd`, `carro.gd`.
- Pista cinza de 1,66 km com zebra, grama, guard-rail e volta cronometrada. Piloto automático: 1:17.
- Controles: botões, volante, inclinação, teclado e controle Bluetooth. Menu, painel, som e vibração.
- Carro: `arte/carros/milano95/original.glb` → `bash tools/preparar_carro.sh` → `jogo/carros/milano95/`. Cores nos `.tres`.
  `visual_carro.gd` aplica o `.tres` com o nome do material, gira rodas e volante e acende o freio.
- Capturas em `docs/capturas/`: cerca de 100 a 200 fps neste PC, até 112 draw calls e 257 mil triângulos.

## O que o Rafael disse (2026-12-23)

- Dirigiu no S22 com mais de 60 fps. Som do motor aceitável.
- Gostou muito mais do volante e da inclinação do que dos botões.

## Ainda não verificado

- Fps da 0.1.2 no S22 com o carro novo.
- Vibração e controle Bluetooth. Inclinação no navegador pode não funcionar.

## Próximo passo

1. Item 5 do `ROADMAP.md`: pista (asfalto, zebras, vegetação, arquibancadas, placas). Depois luz, som, HUD e fantasma.
2. Defeitos visuais a resolver com a luz: sombra azulada demais, que esverdeia o amarelo na web; interior escuro;
   guard-rail estourado no sol; capô preto quase sem reflexo.
3. Ajuste de direção: `assistencias.gd`, `entrada_jogador.gd`, arquivo do carro e `camera_carro.gd`.
4. Envio só de documentação: `[skip ci]` na mensagem do commit.

## Links

- Web: https://rafaelpozzer.github.io/jogo-corrida/
- APK: https://github.com/rafaelpozzer/jogo-corrida/releases/download/teste/corrida.apk

## Rafael e computador

- Celular Galaxy S22, mais forte que o "intermediário" do objetivo.
- GitHub `rafaelpozzer` (não `rafapozzer`), repositório público `jogo-corrida`. O gh usa `GH_CONFIG_DIR=C:/Jogos/ferramentas/gh/config`.
- Windows 11, i5-1335U, 16 GB, vídeo integrado. Ferramentas em `C:\Jogos\ferramentas`: godot 4.8 (portátil), gh, jdk 17, android-sdk.
- Blender 5.1.2 em `C:\Program Files\Blender Foundation\Blender 5.1`. Scripts `.ps1` são bloqueados: usar bash.

## Riscos abertos

- O navegador guarda a versão web por até 10 minutos: depois de publicar, recarregar sem cache.
- O painel do navegador oculto limita a página a 1 fps: não medir desempenho por ele.
- A cópia antiga no OneDrive está desatualizada; o Rafael pode apagá-la.
