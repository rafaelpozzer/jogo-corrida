# Estado do projeto

Atualizado em 2026-12-23. Máximo de 80 linhas; reescrever, não acumular.

**Fase atual:** 1 (Direção), versão 0.1.0 construída. O Rafael dirigiu e achou bom:
não trava e obedece aos comandos (2026-12-23). **Fase 2 proposta; aguardando o ok dele para começar.**
Pasta oficial: `C:\Jogos\corrida`. Fase 0 aprovada em 2026-12-23.

## O que funciona

- Hatch iniciante: 0–100 em 12,0 s, 100–0 em 43 m, 168 km/h, 0,86 g. Dados em `jogo/dados/carros/`.
- Física em `jogo/scripts/carro/`: `roda.gd` (suspensão e pneu), `transmissao.gd`, `assistencias.gd`, `carro.gd`.
- Pista cinza de 1,66 km com zebra, grama, guard-rail e volta cronometrada. Piloto automático: 1:17.
- Controles: botões, volante, inclinação, teclado e controle Bluetooth. Menu, painel, som e vibração.
- Capturas em `docs/capturas/`. Neste PC, 100 a 220 fps, até 97 draw calls e 209 mil triângulos.

## Ainda não verificado

- Em aparelho real: fps no S22, sentido da inclinação, vibração e controle Bluetooth.
- Som: sintetizado e nunca ouvido por ninguém; só foi conferido que toca sem erro.
- Inclinação no navegador pode não funcionar.

## Próximo passo

1. Só com o ok do Rafael, começar a Fase 2: buscar 3 a 5 modelos de carro gratuitos e apresentar (não baixar sem ok).
2. Ele não disse em qual aparelho dirigiu nem comentou fps, som, inclinação e vibração: perguntar quando der.
3. Ajuste de direção, se ele pedir: `assistencias.gd` e `entrada_jogador.gd` (vira pouco ou demais); aderência,
   barra e queda_apos_pico no arquivo do carro (escorrega); `camera_carro.gd` (câmera).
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
