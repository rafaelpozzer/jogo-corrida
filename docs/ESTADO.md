# Estado do projeto

Atualizado em 2026-12-23. Máximo de 80 linhas; reescrever, não acumular.

**Fase atual:** 0 (Base), aprovada pelo Rafael e em execução. Pasta oficial: `C:\Jogos\corrida`.

## O que funciona

- Cena simples: chão, sol com sombra, anel girando a 120 Hz com interpolação, fps, botão de toque.
- `tools/capturar.sh` e `tools/exportar.sh`. Web testada no navegador deste PC (abre e o botão responde).
- APK arm64 de 27 MB, assinado com chave de teste; assinatura verificada. Ainda não aberto em celular.
- Medido neste PC a 1280x720: Mobile cerca de 265 fps, Compatibility cerca de 95 fps, até 14 draw calls.

## Tarefa em andamento

- Publicar no GitHub. `.github/workflows/build.yml` está escrito e **nunca rodou**. Git local iniciado, sem commit.

## Próximo passo

1. Rafael conclui o login (`gh auth login`, aba "login GitHub" do terminal).
2. Configurar o e-mail do commit como o noreply do GitHub (repositório público) e fazer o primeiro commit.
3. Criar o repositório público, ativar Pages com origem "GitHub Actions" e gravar o segredo `CHAVE_TESTE_B64`
   (base64 de `C:\Jogos\ferramentas\godot\editor_data\keystores\debug.keystore`).
4. Enviar, acompanhar a automação, testar o link e mandar link e APK para o Rafael.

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
