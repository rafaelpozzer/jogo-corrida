# Jogo de corrida realista para Android

Dono: Rafael. Entende de engenharia, está começando no Claude Code. Fale em português, sem jargão
desnecessário, e diga exatamente onde clicar quando algo depender dele.

**Objetivo:** o melhor jogo de corrida para Android possível, com dois mundos: Street/GT (primeiro)
e Fórmula (depois, sobre a mesma física).

**Prioridades, nesta ordem:** (1) dirigir gostoso no toque; (2) visual realista; (3) 60 fps estáveis
em celular intermediário; (4) quantidade de conteúdo. Um carro e uma pista excelentes valem mais
do que dez medianos.

## Decisões fechadas (não reabrir)

- Motor: Godot 4, última estável, em GDScript. Sem C#. Sem `VehicleBody3D`. Física Jolt.
- Renderizador: Mobile (Vulkan) no Android; Compatibility na web.
- Testes: GitHub Pages (web, sem threads, só jogabilidade) e APK (referência de qualidade gráfica).
- Orçamento zero: só ferramentas e assets gratuitos. Nada de compra, assinatura ou teste com cartão.
- Higgsfield MCP: desligado até o Rafael autorizar. Unreal: só divulgação, a partir da Fase 9.

## Rotina de trabalho

1. Trabalhe em uma tarefa pequena por vez.
2. Ao terminar cada tarefa: teste, atualize `ESTADO.md` e `ROADMAP.md`, faça um commit. Não espere
   o contexto encher: a compactação pode acontecer sem aviso.
3. Em tarefa longa, atualize o `ESTADO.md` também no meio do caminho.
4. Ao fim de cada fase, com tudo salvo, avise que ele pode usar `/clear`.
5. Busque trechos em vez de ler arquivos inteiros. Nunca leia binários, `.glb`, `.import` ou logs completos.
6. Subagente só para pesquisa ou leitura volumosa, trazendo apenas o resumo.
7. Scripts com até cerca de 300 linhas e uma responsabilidade cada.
8. Se a mesma correção falhar 3 vezes, pare, registre o que tentou e apresente opções.

## Fases

- Execute somente a fase aprovada. Ao fim dela: gere o build, mande o link, diga em até 10 linhas o
  que testar e **pare até ele aprovar**. Fases em `docs/ROADMAP.md`.

## Pedir autorização antes de

- Instalar programas, baixar modelos de carro, gastar créditos ou dinheiro, contratar serviços.
- Implementar qualquer item de "Diferenciais" do `docs/DESIGN.md`.

## Regras técnicas

- Física a 120 Hz com interpolação. Parâmetros de carro em `Resource`, nunca fixos no código.
- Entrada, simulação e apresentação separadas (o online depende disso).
- Blender em segundo plano, scripts em `tools/blender/`, exportando `.glb`.
- Verificação visual obrigatória: depois de toda mudança visual, gerar captura em `docs/capturas/`
  com fps, draw calls e triângulos, abrir a imagem, criticar com honestidade e corrigir antes de
  mostrar. Nunca dizer que ficou bom sem ter olhado.
- Todo modelo, textura e som precisa de registro em `docs/ASSETS.md` antes de entrar no jogo, com
  licença que permita uso comercial, modificação e redistribuição.
- Nunca colocar chave de assinatura, senha ou token no repositório.

## Marcas

Não usar nomes, logotipos, pinturas, pilotos, equipes ou circuitos reais, nem "F1", "Formula 1",
"Grand Prix" e "Forza", no jogo ou na loja. Não copiar textos, interface ou assets de outros jogos.

## Honestidade

Se algo não der para fazer com qualidade, diga cedo e proponha a melhor alternativa.

## Mapa das pastas

| Caminho | Conteúdo |
|---|---|
| `docs/ESTADO.md` | Fase atual, próximo passo, bugs (máx. 80 linhas; reescrever, não acumular) |
| `docs/ROADMAP.md` | Fases e tarefas com caixas de seleção |
| `docs/DECISOES.md` | Data, decisão, motivo, alternativa descartada (só acrescentar) |
| `docs/DESIGN.md` | Regras e sistemas do jogo (ler só a seção necessária) |
| `docs/ASSETS.md` | Origem e licença de cada asset |
| `PROMPT_JOGO_CORRIDA_v2.md` | Documento original; não precisa ser relido |
| `jogo/` | Projeto Godot (cenas, scripts, materiais) |
| `arte/` | Modelos originais, fora do jogo |
| `tools/` | Comandos em bash e scripts do Blender |
| `.github/workflows/build.yml` | Gera link web e APK a cada envio para `main` |

## Comandos (Git Bash, na raiz)

- `bash tools/capturar.sh`: capturas e medidas nos dois renderizadores (cerca de 2 min; `METODOS=mobile` roda só um).
- `bash tools/exportar.sh [web|android]`: gera `build/web` e `build/corrida.apk` (cerca de 30 s cada).
- `bash tools/testar.sh`: física, pista e jogo com toques simulados (cerca de 1,5 min). Rodar após mexer em física ou entrada.
- `bash tools/gerar_pista.sh`: regera a pista a partir de `jogo/ferramentas/gerar_pista.gd`.
- `bash tools/preparar_arvores.sh`, `bash tools/preparar_texturas.sh`: refazem árvores (cerca de 3 min) e texturas a partir de
  `arte/polyhaven/` (fora do git; `node tools/baixar_polyhaven.mjs` baixa de novo).
- `bash tools/gerar_sons.sh`: refaz todos os sons a partir de `jogo/ferramentas/gerar_sons.gd` (cerca de 5 s).
- `bash tools/preparar_carro.sh`: refaz o carro no Blender a partir de `arte/` (cerca de 10 s).
- `node tools/servir.mjs`: abre a versão web em http://localhost:8060.
- Godot: `C:\Jogos\ferramentas\godot\Godot_v4.8-stable_win64_console.exe`; outro caminho pela variável `GODOT`.
