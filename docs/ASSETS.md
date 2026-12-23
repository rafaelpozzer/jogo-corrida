# Assets

Nada entra no jogo sem registro. A licença precisa permitir uso comercial, modificação e redistribuição.

| Arquivo | Tipo | Origem (link) | Autor | Licença | Data | Alterações |
|---|---|---|---|---|---|---|
| `jogo/sons/*.res` | Som | `jogo/ferramentas/gerar_sons.gd` | Projeto | Própria | 2026-12-23 | Sintetizados com `tools/gerar_sons.sh`: motor em 7 giros (leve e forte), pneu, vento, terra, zebra, troca e batida |
| `jogo/materiais/ruido.res`, `jogo/pistas/cinza/*` | Textura e malhas | `jogo/ferramentas/gerar_pista.gd` | Projeto | Própria | 2026-12-23 | Gerados por script |
| `arte/carros/milano95/original.glb`, `jogo/carros/milano95/*` | Carro | [Milano '95 - Low poly model](https://sketchfab.com/3d-models/milano-95-low-poly-model-122a22d210234596ad23623588d0d166) | [Daniel Zhabotinsky](https://sketchfab.com/DanielZhabotinsky) | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) | 2026-12-23 | `tools/preparar_carro.sh`: sem placas, emblemas e letras do pneu; peças juntadas por material; texturas reduzidas; pintura e materiais novos |
| `jogo/materiais/texturas/asfalto_*.jpg` | Textura | [Asphalt Track](https://polyhaven.com/a/asphalt_track) | Dimitrios Savva | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | 2026-12-23 | `tools/preparar_texturas.sh`: cinza normalizado e reduzida |
| `jogo/materiais/texturas/grama_*.jpg` | Textura | [Leafy Grass](https://polyhaven.com/a/leafy_grass) | Charlotte Baglioni | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | 2026-12-23 | `tools/preparar_texturas.sh`: reduzida; recolorida no material |
| `jogo/materiais/arvores/*` (colunas 0 a 2) | Árvores | [Fir Sapling Medium](https://polyhaven.com/a/fir_sapling_medium) | Rob Tuytel, Rico Cilliers | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | 2026-12-23 | `tools/preparar_arvores.sh`: modelo 3D transformado em fotos |
| `jogo/materiais/arvores/*` (coluna 3) | Árvore | [Tree Small 02](https://polyhaven.com/a/tree_small_02) | Rico Cilliers | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) | 2026-12-23 | `tools/preparar_arvores.sh`: modelo 3D transformado em fotos |
| `jogo/materiais/texturas/letreiros.png` | Textura | `jogo/ferramentas/preparar_texturas.gd` | Projeto | Própria | 2026-12-23 | Marcas inventadas, escritas com a fonte padrão do Godot |
