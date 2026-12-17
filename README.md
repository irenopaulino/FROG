# BLUE LAKE TALES — Godot 1.0.1
Projeto nativo em Godot 4.x, com o conteúdo aprovado do protótipo HTML. O projeto principal usa GDScript, CanvasItem, recursos de textura e áudio da Godot. Não precisa do navegador ou de um WebView.

## Jogar
Importe `project.godot` na Godot. F5 abre `Main.tscn`, a versão de teste com interface limpa.
- A/D ou setas: mover. Espaço/Z/W/seta para cima: pular e pular novamente no ar.
- X/J/K: língua. Cinco insetos carregam veneno; tocar um predador/boss consome a carga.
- S/baixo: mergulhar. M: música. F: tela cheia. Esc: pausa.
- Mobile: cinco controles pixelados iguais ao HTML aprovado, sempre visíveis durante a jogabilidade. Os cinco botões usam as opacidades do HTML original. Pausa, música e tela cheia ficam no espaço livre superior central, sem cobrir os três painéis nem ocupar o espaço dos controles. A renderização usa o viewport nativo 480×270 com ampliação sem suavização. Preferir orientação paisagem.
- No mapa selecione qualquer fase para testar. Os checks registram a conclusão. Placar local por fase: tempo, insetos e inimigos derrotados, incluindo boss.

## Desenvolvimento
Abra `Developer.tscn` e execute com F6 no editor. As teclas 1–5 abrem a arena do boss correspondente. F2: mapa. F3: reiniciar. F4: arena. F5 (dentro do jogo): carregar veneno. F6 (dentro do jogo): prévia do final. Arquivos e saves do desenvolvedor separados dos saves dos jogadores.
A geometria e o posicionamento de inimigos/insetos estão em `assets/blue_lake/campaign.json`; os atlas de pixel art vieram do HTML aprovado. Mudanças de geometria exigem atualizar também os atlas de terreno.

## Progressão
Cinco percursos de três trechos, cinco arenas, 3 pontos de vida; velocidades dos predadores 100%, 106,5%, 113,5%, 122%, 134%. Os bosses precisam de 3, 4, 5, 6 e 7 cargas de veneno. A janela de reação diminui e a garça ataca em cadeias. O último chefe exige alta precisão e é deliberadamente difícil.

## Validação
`godot --headless --editor --import --quit`
`godot --headless -- --qa`
Teste automatizado: cinco botões e áreas de toque, comandos simultâneos, pausa, todos os cinco percursos com colisão e salto (invulnerabilidade apenas nessa verificação geométrica), captura de insetos, recarga e consumo do veneno em todas as arenas, conclusão dos chefes e retorno ao mapa. Executado na Godot 4.8. Não substitui playtest humano nem teste de desempenho em Android. A migração preserva os atlas e o layout de fases; comportamentos e efeitos foram reimplementados em GDScript, então não se afirma equivalência visual/quadro a quadro.

O preset Web usa exportação de thread única. Instale os templates da versão da Godot utilizada antes de exportar executáveis ou Web.
