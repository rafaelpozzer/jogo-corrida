# Estado do projeto

Atualizado em 2026-12-23. Máximo de 80 linhas; reescrever, não acumular.

**Fase atual:** 0 (Base) aprovada em 2026-12-23. Fase 1 (Direção) planejada, **ainda sem ok para executar**. Pasta oficial: `C:\Jogos\corrida`.

## O que funciona

- Cena simples: chão, sol com sombra, anel girando a 120 Hz com interpolação, fps, botão de toque.
- `tools/capturar.sh` e `tools/exportar.sh`. Web testada no navegador deste PC (abre e o botão responde).
- APK arm64 de 27 MB, assinado com chave de teste; assinatura verificada. Web e APK abriram no Galaxy S22 (fps não informado).
- Automação do GitHub: gera e publica web e APK em cerca de 1 minuto. Site público testado neste PC a 61 fps.
- Link web: https://rafaelpozzer.github.io/jogo-corrida/
- APK: https://github.com/rafaelpozzer/jogo-corrida/releases/download/teste/corrida.apk
- Medido neste PC a 1280x720: Mobile cerca de 265 fps, Compatibility cerca de 95 fps, até 14 draw calls.

## Tarefa em andamento

- Aguardando o ok do Rafael para o plano da Fase 1, em `ROADMAP.md`.

## Próximo passo

1. Com o ok, começar pela tarefa 1 da Fase 1 (dados do carro iniciante). Ler a seção 1 do `DESIGN.md`.
2. Envio só de documentação: usar `[skip ci]` na mensagem do commit para não gerar build à toa.

## Respostas do Rafael

- Celular: Galaxy S22, mais forte que o "intermediário" do objetivo. 60 fps nele não garante 60 em um intermediário.
- GitHub: conta `rafaelpozzer` (não `rafapozzer`), repositório público `jogo-corrida`. O gh usa `GH_CONFIG_DIR=C:/Jogos/ferramentas/gh/config`.
- Primeiro carro: iniciante, o pior do jogo em desempenho, mas com estilo.

## Computador

- Windows 11, i5-1335U, 16 GB, vídeo integrado. Serve para Godot e Blender, não para a Unreal.
- Ferramentas em `C:\Jogos\ferramentas`: godot 4.8 (modo portátil), gh, jdk 17, android-sdk.
- Blender 5.1.2 em `C:\Program Files\Blender Foundation\Blender 5.1`. Scripts `.ps1` são bloqueados: usar bash.

## Bugs e riscos abertos

- O painel do navegador oculto limita a página a 1 fps: não medir desempenho por ele.
- A cópia antiga no OneDrive está desatualizada; o Rafael pode apagá-la.
