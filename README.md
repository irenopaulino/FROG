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
Cinco percursos de três trechos, cinco arenas, 3 pontos de vida; velocidades dos predadores 88%, 102%, 114%, 126%, 139%. Os bosses precisam de 3, 4, 5, 6 e 7 cargas de veneno. A janela de reação diminui e a garça ataca em cadeias. O último chefe exige alta precisão e é deliberadamente difícil.

## Validação
`godot --headless --editor --import --quit`
`godot --headless -- --qa`
Teste automatizado: cinco botões e áreas de toque, comandos simultâneos, pausa, todos os cinco percursos com colisão e salto (invulnerabilidade apenas nessa verificação geométrica), captura de insetos, recarga e consumo do veneno em todas as arenas, conclusão dos chefes e retorno ao mapa. Executado na Godot 4.8. Não substitui playtest humano nem teste de desempenho em Android. A migração preserva os atlas e o layout de fases; comportamentos e efeitos foram reimplementados em GDScript, então não se afirma equivalência visual/quadro a quadro.

O preset Web usa exportação de thread única. Instale os templates da versão da Godot utilizada antes de exportar executáveis ou Web.

## Trilha e tocas de precisão (Godot)
Cada trecho inclui uma trilha externa com 7 a 9 desafios. Capture insetos, pouse nos galhos marcados ou alcance flores com a língua. A seta indica quando voltar. A margem de baixo permite subir de novo. As folhas cobrem a passagem para a arena depois do último trecho.

Cada fase tem três tocas obrigatórias, com quatro salas por toca. A barreira bloqueia a trilha também pelo alto e pela água. Pouse junto à toca e aperte Baixo (S, seta para baixo ou botão de mergulho no celular). Cada solução solta uma raiz. Pouse na saída à direita e aperte Baixo para avançar. Depois de quatro raízes, a trilha reabre no mesmo ponto. As folhas cobrem a troca de sala e os controles são liberados após a abertura. Cair nos espinhos mantém os acertos e o tempo restante. A sequência cronometrada só reinicia se o tempo acabar. Após concluir uma clareira, o botão de tentar novamente após derrota no percurso mantém as clareiras concluídas nessa partida e retoma o último checkpoint. Voltar ao menu não salva as clareiras. Esta versão começa um ranking e checkpoints de arena próprios. A conclusão das fases é preservada.

- Barro brilhante mantém impulso por alguns instantes. As tábuas rachadas têm uma barra de tempo e reaparecem após cair. As bases azuis oscilam verticalmente.
- Números indicam a ordem dos pousos. Flores pedem a língua. Na memória, volte à primeira base para rever os números. Nas corridas o relógio começa no primeiro acerto.
- Nos puzzles de luz, cada flor inverte a si mesma e as vizinhas imediatas. Acenda todas ou reproduza os pontos acima das flores. Na extremidade só há uma vizinha.
- A validação com `--qa` percorre as 60 salas com comandos simulados a 120 Hz e resolve as luzes por busca. O cronômetro da rota inclui as salas e exclui o chefe. A simulação conhece as sequências e usa proteção contra inimigos na travessia. Os tempos não medem a duração da primeira partida humana.

O deslocamento usa uma animação curta de salto sem impulso físico. O pulo e o pulo duplo exigem dois comandos distintos. O teste automatizado inclui toque com evento de mouse duplicado, tentativa de terceiro salto e entrada manual.
