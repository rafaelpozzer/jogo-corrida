# Estado do projeto

Atualizado em 2026-12-23. Máximo de 80 linhas; reescrever, não acumular.

**Fase atual:** Fase 3 (Corrida), autorizada em 2026-12-23. Tarefas 1 e 2 prontas; a próxima é a 3 (pilotos).
Versão 0.2.1: botão "Corrida com 7 adversários" no menu, além do contrarrelógio.
Pasta oficial: `C:\Jogos\corrida`.

## O que funciona

- Hatch iniciante: 0–100 em 12,0 s, 100–0 em 43 m, 168 km/h, 0,86 g. Dados em `jogo/dados/carros/`.
- Física em `jogo/scripts/carro/`: `roda.gd` (suspensão e pneu), `transmissao.gd`, `assistencias.gd`, `carro.gd`.
- Pista cinza de 1,66 km com zebra, grama, guard-rail e volta cronometrada. Piloto automático: 1:17.
- Cenário: `construtor_cenario.gd` (chamado por `gerar_pista.gd`) faz guard-rail, arquibancadas, pórtico e placas; `pista.gd`
  monta tudo, espalha 1700 árvores e o público. Só visual: as colisões não mudaram.
- Luz: `jogo/cenas/fim_de_tarde.tscn` (sol, neblina, cor), céu em `materiais/ceu.gdshader`, `scripts/pista/ambiente.gd` cria 10
  pontos de reflexo que só o carro usa. Shader próprio novo precisa de `cor.gdshaderinc`, senão a cor sai errada na web.
- Som: `som_carro.gd` mistura camadas de `jogo/sons/` por giro e carga, mais troca, zebra e batida.
- Painel: `painel.gd` (parte fixa separada da que muda), `mini_mapa.gd`, `botao_icone.gd`. "Recomeçar da largada" fica na pausa.
- Fantasma: `volta_gravada.gd` (dados e arquivo) e `fantasma.gd` (grava, compara, mostra). Só volta válida e mais rápida
  substitui. Um arquivo por pista e carro em `user://`. Desliga nas configurações.
- Corrida: `scripts/corrida/adversarios.gd` cria 7 carros, alinha no grid (jogador em último) e recoloca quem ficar preso.
  `piloto_automatico.gd` tem faixa, `outros` (freia atrás de quem está à frente) e `a_cada`. Ainda não ultrapassa, não há
  contagem, posição nem chegada (tarefas 3 e 4). `visual_adversario.gd` troca para malha leve além de 34 m.
  `testes/medir_fisica.tscn` mede o custo da física (fora do `testar.sh`).
- Batidas: `carro.gd` emite `batida(tranco)`; som, vibração e câmera reagem. Colisão com o contorno do modelo em `carro.tscn`.
  Testes: `teste_batida` (11 batidas de propósito) e `teste_corrida_agressiva` (jogador bate em quem estiver na frente).
- Controles: botões, volante, inclinação, teclado e controle Bluetooth. Menu, painel, som e vibração.
- Carro: `arte/carros/milano95/original.glb` → `bash tools/preparar_carro.sh` → `jogo/carros/milano95/`. Cores nos `.tres`.
  `visual_carro.gd` aplica o `.tres` com o nome do material, gira rodas e volante e acende o freio.
- Capturas em `docs/capturas/`: ver `medidas_*.json`. Com 8 carros: cerca de 137 draw calls e 355 mil triângulos no modo Android,
  186 no modo web; 62 a 79 fps neste PC. No navegador de verdade, a corrida parada na largada deu 31 fps (versão de depuração). Download web comprimido: cerca de 20 MB.

## O que o Rafael disse (2026-12-23)

- Dirigiu no S22 com mais de 60 fps; com 8 carros (0.2.0), 60 ou mais. Som do motor aceitável.
- Gostou muito mais do volante e da inclinação do que dos botões.

## Ainda não verificado

- Câmera e vibração da batida na mão do Rafael. Fps da corrida no navegador do celular (deve ser baixo: 31 no PC).
- Som novo: medido (sem estouro nem estalo), mas ninguém ouviu ainda.
- Vibração e controle Bluetooth. Inclinação no navegador pode não funcionar.

## Próximo passo

1. Tarefa 3: pilotos com traçado, ultrapassagem, defesa, erros e níveis. Se o fps cair no S22: reduzir `SUBPASSOS` da roda
   nos adversários, depois a troca de malha para mais perto.
2. Defeitos visuais que sobraram: interior escuro e com textura borrada (limite do modelo); na web o carro quase não
   reflete a pista e as árvores são mais claras que no Android.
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
