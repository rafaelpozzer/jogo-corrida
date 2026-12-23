# Design do jogo

Leia só a seção necessária. A pesquisa de referências (Forza Horizon 6, Forza Motorsport, F1 25) e a
marcação Essencial / Depois / Talvez de cada sistema **ainda não foram feitas**. Sessões de 3 a 8 minutos.

## 1. Dirigibilidade

- Física a 120 Hz, com interpolação na renderização.
- Quatro rodas por raycast, com mola, amortecedor e barra estabilizadora.
- Pneus: Pacejka simplificada, forças lateral e longitudinal combinadas, sensíveis a carga e temperatura.
- Transferência de peso; downforce e arrasto que crescem com a velocidade; vácuo e ar sujo.
- Motor com curva de torque, câmbio, embreagem simplificada, diferencial, tração dianteira, traseira ou integral.
- Superfícies: asfalto, zebra, grama, brita, pista molhada.
- Testes automáticos por carro: 0–100 km/h, frenagem 100–0, velocidade máxima, aceleração lateral,
  comparados com faixas realistas da categoria.
- Controles: inclinação, volante virtual, botões, controle Bluetooth; sensibilidade, zona morta e curva
  ajustáveis. Vibração ao tocar zebra, travar roda e trocar marcha.
- Assistências ajustáveis: ABS, tração, estabilidade, direção, frenagem, câmbio automático, linha ideal
  colorida por velocidade. Presets: Iniciante, Intermediário, Simulação.

## 2. Gráficos

O renderizador Mobile não tem SSR, SSAO, SDFGI, TAA nem névoa volumétrica.

- Pintura do carro (material mais importante): PBR, clearcoat, flocos metálicos, Fresnel, reflexo do ambiente.
- Reflexos: HDRI de céu e `ReflectionProbe` ao longo da pista.
- Luz: lightmaps assados, sombra dinâmica só perto dos carros, oclusão assada nas texturas.
- Imagem: AgX ou ACES, bloom discreto, correção de cor, MSAA, desfoque de movimento leve e opcional.
- Pista: asfalto em duas escalas, borracha na linha ideal, remendos, zebras gastas, marcas de pneu,
  vegetação com LOD, arquibancadas, placas.
- Clima e hora: dia, fim de tarde, noite, chuva (asfalto molhado, gotas, spray).
- Câmeras: perseguição perto e longe, capô, cockpit, TV no replay; FOV e tremor variam com a velocidade.
- Perfis Baixo, Médio, Alto, Ultra; detecção automática; resolução dinâmica.
- Orçamento inicial (ajustar medindo no celular): jogador 60–100 mil triângulos, rivais 15–30 mil com LODs,
  até 700 mil visíveis, menos de 250 draw calls, texturas ASTC.

## 3. Origem dos carros e assets

1. Buscar só modelos gratuitos (Fab, Sketchfab e similares) com licença adequada. Apresentar 3 a 5 opções
   com link, autor, licença, polígonos, interior e rodas separadas. O Rafael escolhe; não baixar sem ok.
   Se nenhum tiver qualidade, dizer e mostrar o custo de um bom.
2. Blender: limpar malha, separar rodas, portas, vidros e luzes, reduzir, LODs, UVs, materiais, assar mapas,
   descaracterizar marcas.
3. Por script só o que funciona bem: pista a partir de curva, zebras, guard-rails, placas, prédios, rodas.

Texturas e HDRIs: Poly Haven e ambientCG, conferindo a licença de cada item. Carros verossímeis para o
segmento, sem copiar modelo específico. Pendente: sugerir 5 nomes para o jogo e conferir na Play Store.

## 4. Sistemas comuns

- Corrida rápida, contrarrelógio com fantasma, campeonato, treino livre, tutorial.
- IA com personalidade (agressividade, consistência, erro), na mesma física do jogador, sem trapaça de velocidade.
- Rebobinar, replay com câmeras de TV, modo foto.
- Dano visual e mecânico configurável, bandeiras, punições por cortar pista.
- HUD: velocidade, marcha, RPM, posição, voltas, diferenças, mini-mapa, pneus.
- Som em camadas por RPM e carga, turbo, escape, vento, pneu, zebra, eco em túnel.
- Salvamento local com versão e migração.

## 5. Mundo Street/GT

- Garagem e coleção, com categorias por índice de desempenho.
- Upgrades: motor, turbo, freio, suspensão, pneu, peso, câmbio, aerodinâmica.
- Tunagem: pressão, cambagem, convergência, molas, barras, marchas, diferencial, downforce.
- Pintura e editor de adesivos em camadas.
- Eventos: circuito, sprint, drift, arrancada, radar de velocidade, desafio semanal.
- Progressão: nível do piloto, maestria por carro, pontos de habilidade.
- Mundo aberto: Talvez. Não começar por ele.

## 6. Mundo Fórmula

- Fim de semana: treino, classificação em etapas, volta de formação, largada com luzes, corrida.
- Pneus macio, médio, duro, intermediário e chuva, com desgaste, temperatura e queda de rendimento.
- Pit stop com minigame opcional, estratégia, combustível, clima variável.
- Aerodinâmica ativa (curva e reta), bateria, modo de ultrapassagem a menos de 1 segundo do carro à frente.
- Safety car, safety car virtual, bandeira vermelha. Engenheiro no rádio, em português.
- Carreira de piloto e equipe: contratos, rivalidade, pesquisa e desenvolvimento, instalações, orçamento,
  patrocinadores, dois pilotos.

## 7. Diferenciais (todos "Depois"; confirmar cada um antes de implementar)

- Identidade brasileira: serra com neblina, litoral, metrópole à noite, interior de terra vermelha (lugares fictícios).
- Carreira única das ruas à Fórmula.
- Desafio do dia, com fantasma e ranking (no início, só local).
- Desafiar por link: mandar um fantasma para um amigo.
- Modo Engenheiro: telemetria comparada com o fantasma e dica de acerto em linguagem simples.
- Treinador de pilotagem: treino da curva em que mais se perde tempo.
- Replay curto vertical para compartilhar.
- Rival que evolui e lembra das disputas.

## 8. Negócio, online e loja

- Sem loot box nem vantagem paga. Economia em arquivo de dados.
- Etapa A: fantasmas e ranking assíncronos, backend gratuito ou barato.
- Etapa B: tempo real até 8 jogadores, servidor autoritativo, previsão no cliente, interpolação.
  Apresentar opções e custo mensal antes de contratar.
- Play Store: AAB assinado, nível de API exigido na data, privacidade, classificação indicativa, ficha.
  Conta pessoal nova: teste fechado com 12 testadores por 14 dias; avisar com antecedência.
- Capturas da loja sempre do jogo real no celular; imagem da Unreal não pode se passar por jogabilidade.
- Higgsfield, se autorizado: `https://mcp.higgsfield.ai/mcp`; consultar saldo, estimar custo, gerar uma amostra
  e esperar ok antes de lote; registrar em `ASSETS.md`. Não usar para o carro do jogador.
