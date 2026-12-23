# Decisões

Só acrescentar.

| Data | Decisão | Motivo | Alternativa descartada |
|---|---|---|---|
| 2026-12-23 | Godot 4 (última estável, hoje 4.8) em GDScript | Decidido pelo Rafael; C# não exporta para a web | Unreal, C# |
| 2026-12-23 | Física própria por raycast, com Jolt nas colisões | Controle da dirigibilidade | `VehicleBody3D` |
| 2026-12-23 | Web sem threads, em Compatibility | O GitHub Pages não envia os cabeçalhos exigidos por threads | Web com threads |
| 2026-12-23 | APK é a referência gráfica; web só para jogabilidade | A web não tem o renderizador Mobile | Julgar visual pela web |
| 2026-12-23 | Orçamento zero; Higgsfield desligado | Decidido pelo Rafael | Assets e serviços pagos |
| 2026-12-23 | Street/GT antes da Fórmula | Decidido pelo Rafael | Fórmula primeiro |
| 2026-12-23 | Unreal só para divulgação, na Fase 9 | O PC atual (16 GB, vídeo integrado) não atende à recomendação da Epic | Usar Unreal agora |
| 2026-12-23 | Projeto em `C:\Jogos\corrida` | O OneDrive pode travar arquivos do Git e do Godot | Manter no OneDrive |
| 2026-12-23 | Primeiro carro: iniciante, o mais fraco do jogo, com estilo | Pedido do Rafael; dá sentido à evolução | Cupê esportivo, hatch, GT |
| 2026-12-23 | Repositório público; documento original fora dele | Pages gratuito exige público | Repositório privado |
| 2026-12-23 | Rafael aceitou a licença do Android SDK | Necessária para gerar o APK | Só web |
| 2026-12-23 | Mesma chave de teste no PC e no GitHub (segredo) | O Android recusa atualizar APK com assinatura diferente | Chave nova a cada build |
| 2026-12-23 | Scripts de `tools/` em bash | `.ps1` é bloqueado neste PC; bash roda também no GitHub | PowerShell |
| 2026-12-23 | Rotação da roda por passo implícito, com 3 subpassos | A rigidez do pneu torna a integração direta instável em baixa velocidade | Subir a física acima de 120 Hz |
| 2026-12-23 | Pista gerada antes e salva em arquivo | Gerar ao abrir atrasaria o início no celular | Gerar em tempo de execução |
| 2026-12-23 | Primeiro carro: hatch de tração dianteira, 75 cv, 900 kg | Aprovado pelo Rafael; perdoa erros de iniciante | Tração traseira |
| 2026-12-23 | Volante na tela é o controle padrão; inclinação e botões nas configurações | O Rafael preferiu volante e inclinação aos botões | Botões como padrão |
| 2026-12-23 | Modelo do hatch: Milano 95, CC-BY 4.0 | Escolha do Rafael; desenho genérico, sem copiar carro real | Yugo Koral 45, Fiat Uno 2001 |
| 2026-12-23 | Física mantém as medidas antigas; a roda do modelo é escalada para o raio da física | O Rafael gostou da direção e a diferença é de cerca de 1 cm | Ajustar a física ao modelo |
| 2026-12-23 | GLB original guardado em `arte/`, fora do projeto Godot | O preparo pode ser refeito por script, sem pesar no jogo | Guardar só o resultado |
| 2026-12-23 | Árvores são duas fotos cruzadas, tiradas no Blender dos modelos do Poly Haven | 1700 árvores com 4 triângulos cada; os modelos originais são pesados demais para o celular | Árvores 3D completas |
| 2026-12-23 | Só o visual da pista mudou; colisões iguais às anteriores | O Rafael gostou da direção | Colisão seguindo o perfil do guard-rail |
| 2026-12-23 | Céu desenhado por shader próprio | Sem download, leve e com a cor ajustável | Foto de céu (HDRI) |
| 2026-12-23 | 10 pontos de reflexo fixos, calculados uma vez e vistos só pelo carro | Reflexo da pista na pintura sem custo por quadro relevante | Reflexo em tempo real |
| 2026-12-23 | Curva de cor ACES; na web o sol tem 28% da força | AgX deixava o carro alaranjado; a web soma o sol depois da correção de cor e estoura | AgX, mesma luz nos dois |
| 2026-12-23 | Som do motor sintetizado em 7 giros, cada um com versão leve e forte | Sem download e sem licença de terceiros; na web não há efeitos ao vivo, então o timbre muda misturando camadas | Gravações gratuitas de motor |
| 2026-12-23 | Fantasma grava posição 15 vezes por segundo e é comparado com o próprio tempo, não com o recorde | Arquivo pequeno, repete o caminho com menos de 30 cm de erro, e recorde antigo não tinha fantasma | Regravar os comandos e simular de novo |
| 2026-12-23 | Partes fixas do painel são desenhadas uma vez só | O painel custava cerca de 1 ms por quadro | Redesenhar tudo a cada quadro |
| 2026-12-23 | Adversário usa malha leve além de 34 m e sombra simplificada (4249 triângulos) | Cerca de 40 draw calls e 107 mil triângulos a mais com 7 carros; sombra mais simples que isso se desmancha | Carro completo sempre |
| 2026-12-23 | Adversários têm a mesma física do jogador; os pilotos decidem 30 vezes por segundo | Corrida justa e batidas coerentes; custo de 1 a 2 ms por passo neste PC | Carros sobre trilhos |
| 2026-12-23 | Corrida e contrarrelógio são botões separados; volta de corrida não vale recorde nem fantasma | Outros carros atrapalham a volta e o tempo não seria comparável | Um modo só |
| 2026-12-23 | Forma de colisão do carro segue o contorno do modelo (cantos arredondados) em vez de uma caixa | Os para-choques encostam onde a imagem mostra e as quinas deslizam em vez de enganchar | Caixa simples |
