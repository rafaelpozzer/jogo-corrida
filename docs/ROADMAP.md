# Roadmap

Ao fim de cada fase: build, link, até 10 linhas do que testar e parar até o Rafael aprovar.

## Fase 0. Base — passa se: abre no celular dele pelo link web e pelo APK

- [x] Verificar o computador
- [x] Criar a memória do projeto e os hooks
- [x] Respostas e autorizações do Rafael (ver `ESTADO.md`)
- [x] Instalar Godot 4.8 e modelos de exportação, GitHub CLI, JDK e Android SDK
- [x] Mover o projeto para fora do OneDrive, se autorizado
- [x] Criar o repositório Git e o `.gitignore`
- [x] Projeto Godot: Mobile no Android, Compatibility na web, Jolt, física a 120 Hz
- [x] Cena simples: chão, luz, objeto girando, contador de fps, botão de toque
- [x] Comando de captura: salva imagem em `docs/capturas/` com fps, draw calls e triângulos
- [x] Exportar web (sem threads) e APK neste PC
- [x] Repositório no GitHub e GitHub Actions gerando web (Pages) e APK
- [x] Teste no celular pelos dois caminhos (Galaxy S22, 2026-12-23)

## Fase 1. Direção — passa se: gostoso dirigir por 10 minutos

Aprovado em 2026-12-23. O Rafael dirigiu e achou bom em 2026-12-23.

- [x] 1. Dados do carro iniciante em `Resource`: massa, motor, câmbio, pneus, suspensão, freios
- [x] 2. Física: quatro rodas por raycast, suspensão, pneus, motor, câmbio, diferencial, arrasto
- [x] 3. Testes automáticos: 0–100, 100–0, velocidade máxima, aceleração lateral
- [x] 4. Pista cinza por script: retas, curvas rápidas e lentas, desnível, zebra, grama
- [x] 5. Carro provisório (blocos) com rodas que giram, esterçam e acompanham a suspensão
- [x] 6. Câmera de perseguição com campo de visão que abre com a velocidade
- [x] 7. Toque: botões, volante virtual e inclinação, com sensibilidade ajustável; teclado no PC
- [x] 8. ABS, controle de tração, estabilidade e câmbio automático, ligáveis no menu
- [x] 9. Painel: velocidade, marcha, RPM, tempo de volta, botão de reiniciar; som simples de motor
- [x] 10. Build, teste do Rafael e rodadas de ajuste até ficar gostoso

## Fase 2. Fatia bonita — passa se: a captura convence e roda a 60 fps no APK

Início aprovado e resultado aprovado pelo Rafael em 2026-12-23 (sem informar o fps). Um carro e uma pista; mais carros vêm nas fases 3, 4, 5 e 7.

- [x] 1. Volante como padrão; tela de configurações com salvar e restaurar
- [x] 2. Escolher o modelo do hatch: Milano 95
- [x] 3. Preparar o carro no Blender: marcas, rodas, vidros, luzes, LODs
- [x] 4. Pintura, vidros, faróis e reflexos
- [x] 5. Pista: asfalto, zebras, vegetação, arquibancadas, placas
- [x] 6. Luz de fim de tarde, céu e correção de cor
- [x] 7. Som do motor melhor, HUD definitivo e contrarrelógio com fantasma
- [x] 8. Build e aprovação do Rafael (fps da 0.1.5 no S22 não informado: medir no início da Fase 3)

## Fase 3. Corrida — passa se: corrida completa e disputada, sem travar

Autorizada em 2026-12-23. A tarefa 1 está pronta no código (0.2.0); falta o fps no S22.

- [ ] 1. Oito carros na pista ao mesmo tempo, em cores diferentes, medindo fps no S22 antes de seguir
- [ ] 2. Batida entre carros estável, sem carro voando nem grudando
- [ ] 3. Pilotos do computador: traçado, frenagem, ultrapassagem, defesa e erros, com níveis de dificuldade
- [ ] 4. Grid, contagem de largada, voltas, posição ao vivo e tela de resultado
- [ ] 5. Rebobinar alguns segundos depois de um erro
- [ ] 6. Revisão das assistências e som dos adversários
- [ ] 7. Build, teste do Rafael e ajustes

## Fase 4. Street/GT — passa se: cada upgrade é percebido ao dirigir

- [ ] 3 carros, garagem, upgrades, tunagem, pintura, eventos

## Fase 5. Fórmula — passa se: a estratégia muda o resultado

- [ ] 1 monoposto, pneus, pit stop, energia, aerodinâmica ativa, clima

## Fase 6. Carreira — passa se: 3 horas de jogo sem repetição cansativa

- [ ] Progressão, economia e campeonatos dos dois mundos

## Fase 7. Conteúdo — passa se: mantém fps e tamanho do pacote

- [ ] Mais carros e pistas, noite, chuva, replay, modo foto

## Fase 8. Online — passa se: testado em redes móveis reais

- [ ] Etapa A (assíncrono), depois Etapa B (tempo real)

## Fase 9. Lançamento — passa se: publicado

- [ ] Teste fechado (12 testadores, 14 dias), correções, trailer, ficha da loja
