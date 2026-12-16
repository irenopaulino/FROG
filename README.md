# FROG — Wild Escape

## Estado do repositório
- Godot V0.2: `project.godot`, `Main.tscn`, `scripts/game.gd` (raiz).
- Prévia HTML V1 Remake — Travessia do Brejo: `preview/index.html` (baixar e abrir diretamente no navegador).
- A prévia V1 Remake reconstrói a arte em pixel art cartoon nativa de 480×270, ampliada sem suavização, preservando o código de gameplay da prévia anterior. A arte ainda não foi migrada para a Godot. A V0.1 original não consta no histórico Git.
- Fluxo: testes rápidos por HTML local; GitHub para versões de referência; GAME-SERVER somente para versões aprovadas.
- Nenhum workflow de build ou publicação automática está configurado neste repositório.

Protótipo 2D side-scrolling de plataforma e fuga, em Godot 4.4+ (GDScript, renderer Compatibility). Sem dependências externas.

## Abrir
1. Extraia o ZIP.
2. No Project Manager da Godot, escolha Importar e selecione `project.godot`.
3. Pressione F6 na cena Main ou F5 para iniciar o projeto.

## Controles
| Ação | PC | Mobile (paisagem) |
|---|---|---|
| Locomoção em pequenos saltos | A/D ou setas | Esquerda/direita |
| Pulo grande / segundo pulo | Espaço, Z, W ou seta para cima | PULO (toque novamente no ar) |
| Língua | X, J ou K | LÍNGUA |
| Nadar | A/D; S/baixo para mergulhar (opcional) | Direção e PULO para sair da água |
| Tela cheia | F ou ícone superior direito | Ícone superior direito |
| Reiniciar após fim | R | Toque |

A língua auxilia a mira em moscas próximas à frente do sapo. A fuga é a única defesa: os predadores não podem ser eliminados. Chegue ao refúgio no fim da fase; as 28 moscas são pontuação, não barreira de progresso. Há três pontos de vida e dois checkpoints para quedas. Gaviões e águias avisam antes do mergulho; raposas perseguem no chão.

## Implementação
- CharacterBody2D e colisores reais; plataforma, pequenos saltos, salto duplo e natação.
- Coyote time e jump buffer; velocidade horizontal instantânea, squash/stretch reforçado, partículas, câmera com antecipação e suavização, hit stop na captura de moscas e no dano.
- Arte vetorial procedural, parallax, água animada, HUD, controles touch multitoque, áudio sintetizado.
- Uma fase com 6.140 px de percurso, 28 moscas, nove predadores e dois lagos.

## Limitações desta entrega
O ambiente de geração não dispõe do executável Godot nem de acesso à rede para baixá-lo. A execução do projeto, os exports Android/PC/web e testes em aparelhos reais não foram realizados. O HTML fornecido separadamente é uma prévia independente em Canvas/JavaScript, não um export Godot. Para publicar no Android ou PC, instale os templates de exportação correspondentes na Godot e configure o preset da plataforma. No Android, configure SDK/JDK e assinatura quando necessário.
