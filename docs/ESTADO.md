# Estado do projeto

Atualizado em 2026-12-23. Máximo de 80 linhas; reescrever, não acumular.

**Fase atual:** 2 (Fatia bonita), aprovada em 2026-12-23. Fases 0 e 1 concluídas.
Versão 0.1.4: luz de fim de tarde, céu com nuvens, correção de cor e reflexos da pista no carro.
Pasta oficial: `C:\Jogos\corrida`.

## O que funciona

- Hatch iniciante: 0–100 em 12,0 s, 100–0 em 43 m, 168 km/h, 0,86 g. Dados em `jogo/dados/carros/`.
- Física em `jogo/scripts/carro/`: `roda.gd` (suspensão e pneu), `transmissao.gd`, `assistencias.gd`, `carro.gd`.
- Pista cinza de 1,66 km com zebra, grama, guard-rail e volta cronometrada. Piloto automático: 1:17.
- Cenário: `construtor_cenario.gd` (chamado por `gerar_pista.gd`) faz guard-rail, arquibancadas, pórtico e placas; `pista.gd`
  monta tudo, espalha 1700 árvores e o público. Só visual: as colisões não mudaram.
- Luz: `jogo/cenas/fim_de_tarde.tscn` (sol, neblina, cor), céu em `materiais/ceu.gdshader`, `scripts/pista/ambiente.gd` cria 10
  pontos de reflexo que só o carro usa. Shader próprio novo precisa de `cor.gdshaderinc`, senão a cor sai errada na web.
- Controles: botões, volante, inclinação, teclado e controle Bluetooth. Menu, painel, som e vibração.
- Carro: `arte/carros/milano95/original.glb` → `bash tools/preparar_carro.sh` → `jogo/carros/milano95/`. Cores nos `.tres`.
  `visual_carro.gd` aplica o `.tres` com o nome do material, gira rodas e volante e acende o freio.
- Capturas em `docs/capturas/`: 62 a 104 fps neste PC no modo Android e 66 a 120 no web (oscila entre
  rodadas), até 117 draw calls e 245 mil triângulos. Download web comprimido: ver `index.pck`, cerca de 20 MB.

## O que o Rafael disse (2026-12-23)

- Dirigiu no S22 com mais de 60 fps. Som do motor aceitável.
- Gostou muito mais do volante e da inclinação do que dos botões.

## Ainda não verificado

- Fps da 0.1.4 no S22 com carro, pista e luz novos.
- Vibração e controle Bluetooth. Inclinação no navegador pode não funcionar.

## Próximo passo

1. Item 7 do `ROADMAP.md`: som do motor, HUD definitivo e contrarrelógio com fantasma. Depois item 8 e parar para aprovação.
2. Defeitos visuais que sobraram: interior escuro e com textura borrada (limite do modelo); na web o carro quase não
   reflete a pista e as árvores são mais claras que no Android; topo do painel pouco legível contra o céu (item 7).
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
