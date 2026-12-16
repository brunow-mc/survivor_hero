# Pendências

Trabalho em aberto do Survivor Hero. Atualizar quando um item surgir ou terminar.

## Reorganização da documentação (concluída)

- Piloto do *Spawn system*: concluído (migrado, testado e conferido com o código).
- *Occlusion silhouette*: concluída (migrada, conferida com o código, corrigida e testada).
- *World objects*: concluída (Chambers, Barrier, cenas `@tool` e `RESET`, Portas e detalhes de troca de cena). Cada parte foi migrada, conferida com o código, corrigida e testada.
- *Context Steering*: concluída (migrada, conferida com o código, corrigida e testada).
- *Enemy system*: concluída (migrada, conferida com o código, corrigida e testada).
- *Attack system* e *PowerUp system*: concluída (migrada, conferida com o código, corrigida e testada).
- *Entity anatomy*: concluída (migrada, conferida com o código, corrigida e testada).
- *Player*: concluída (migrada, conferida com o código, corrigida e testada).
- *NavmeshMerger* e *Performance budget*: concluída (migrada, conferida com o código, corrigida e testada).
- *Brief holds*: concluída (migrada, conferida com o código, corrigida e testada).
- *XP & Level-up flow*: concluída (migrada, conferida com o código, corrigida e testada).
- *Debug and test systems*: concluída (migrada, conferida com o código, corrigida e testada).
- *Draw layers* e *Screen fade*: concluída (migrada, conferida com o código, corrigida e testada).
- *Y-sort*: concluída (migrada, conferida com o código, corrigida e testada).
- *Knockback*: concluída (migrada para `enemy-system.md`, conferida com o código, corrigida e testada).
- *World objects* (parte restante): concluída (dividida entre `CLAUDE.md`, `doors.md` e `scene-changes.md`, conferida com o código, corrigida e testada).
- Regras do *GameplayState*: concluída (divididas entre `CLAUDE.md` e `gameplay-state.md`, conferidas com o código, corrigidas e testadas).
- *Node groups*: mantida no `CLAUDE.md` (registro do projeto inteiro), conferida com o código e corrigida, inclusive as descrições em `project.godot`.
- Revisão final do `CLAUDE.md`: concluída (conferida com o código, corrigida e testada). A reorganização em camadas está encerrada.
- Regra de trabalho: cada assunto migrado é conferido com o código, corrigido e testado antes do commit que o fecha.
- Destinos:
  - `CLAUDE.md` (meta medida em KB; hoje cerca de 34 KB): o que vale em qualquer tarefa.
  - `.claude/rules/<sistema>.md`: conhecimento de cada sistema, inclusive rejeições ainda válidas.
  - `.claude/skills/`: só procedimentos (nova fase, novo inimigo, novo poder), no projeto.
  - `docs/`: pendências e histórico real.
- Cuidados:
  - Mover sem resumir; nada se perde sem decisão do usuário.
  - Uma regra vive em um só lugar.
  - Regra que vale sempre fica no `CLAUDE.md`.
  - Um sistema por vez; arquivo novo e remoção do `CLAUDE.md` no mesmo commit.
  - Conferir o texto com o código durante a migração.

## Ferramentas e projeto

- `README.md`: talvez escrever uma descrição de verdade do projeto (futuro, opcional)
- Skills, agents e MCP: escolher quando for usar (MCP preferencialmente só para leitura; skill citando a Godot 4.7.2)
- Trocar `run/main_scene` para o menu principal quando existir; botão "Jogar" via `go_to_scene()`
- `remove_powerup()`/`list_active_powerups()`: sair junto com o `TestPowerups`
- Código e recurso sem uso, avaliar remoção: `get_attack_stats_with_upgrades()`, `apply_powerup()`, `level_down()`, `get_damage_multiplier()`, `PowerUpStatsGlobal.reset()`, `BasePower.get_hit_data()`/`get_attack_data()`, `LevelUpManager.get_current_options()`, `PRIMARY_01_fire.tres`
- Sorteio das opções do menu por raridade: é para isso que existem `common_weight`, `uncommon_weight`, `rare_weight` e `epic_weight` no `LevelUpManager`. Hoje nenhum código os lê: as opções são sorteadas sem peso. A ideia é preliminar
- `HoldGlobal.hold_for()`: sem chamador hoje, mantido de propósito para pausas que terminam só por tempo
- Ferramentas de teste: as teclas de `TestPowerups` e `TestAttackUpgrades` apontam para ids fixos no código. Avaliar ler os ids direto dos controllers, para um poder ou powerup novo ganhar tecla sozinho
- Identificadores de shapes nas fases: F5 pode salvar `stage_01`/`safe_house_01` trocando só os ids das shapes com `resource_local_to_scene = true`. É inofensivo, mas confunde os commits. Investigar o que fazer

## Visual

- Silhueta: uma cor por tipo de inimigo; índice e mapa dos tiles da frente na primeira consulta (antecipar se engasgar); miolo mostrando o personagem; itens futuros com outro script
- Efeitos visuais futuros: usar a faixa de z 51–59
- Tiles alternativos no TileSet: investigar para simplificar `building_02` / `building_02_front` (opcional)
- Árbitro de `modulate`
- Silhueta: medir o custo. Cada inimigo e item roda `_process()` copiando propriedades e chamando `FrontTiles.rect_touches()`, mesmo com a cópia invisível, e o custo de render não foi medido depois dela
- Silhueta do jogador sobre inimigos: avaliar se continua ou sai. Em teste, ela pareceu poluir a tela. Inimigos e itens já só mostram silhueta atrás de tiles da frente; o jogador poderia seguir o mesmo caminho

## Calibragem

- Silhuetas (`outline_color`, `fill_alpha`, `tolerance`), `arrival_hold_seconds` (StageConfig; hoje 0, orientar o usuário), `arrival_fade_seconds` (PlayerSpawner, por fase), `departure_fade_seconds` (StageDoor, por instância), `initial_spawn_delay`, `fallback_*` do snowflake, fades da chamber (`departure/arrival_fade_seconds`, cena base ou instância), `swap_sound_*`, `departure_fade_seconds`/`arrival_fade_seconds` das RoomDoors (Inspector, por instância), `MAIN_MENU_DEPARTURE_FADE_SECONDS` (game over e menu de pausa), `arrival_fade_seconds` do SceneArrival do menu principal, `RESTART_DEPARTURE_FADE_SECONDS`, `orbit_speed_effectiveness`
- `ARRIVAL_CLEARANCE` (6.0)
- DescLabel das opções do level up: (1) alerta da Godot — quebra automática sem largura mínima; funciona porque a largura vem dos contêineres; opcional definir `custom_minimum_size.x`. (2) a descrição vem do Data com `
` manual (convertido em level_up_menu.gd), além do autowrap ligado — funciona, mas o `
` acopla o dado ao tamanho do retângulo/fonte. Rumo: definir a largura e deixar o autowrap garantir o encaixe, usando `
` só como exceção estética
- `SpawnManagerConfig` merece atenção: muitas variáveis ainda não foram bem trabalhadas. Exemplo visto em teste: os inimigos precisam ficar muito longe para o teleporte agir (distâncias, margens da faixa de spawn e afins)
- `steer_enemy_clearance` do gator: falta calibrar. Antes disso, Claude explica ao usuário como esse valor funciona, pois ele ainda não ficou totalmente claro

## Fases, portas e personagens

- Room doors da stage_01: ajustar ao level design
- Horda segue o jogador entre salas: manter ou purgar
- Porta trancada
- Desbloqueio de fases
- Ponto de chegada na safe house conforme a porta de origem
- Safe house sem `NavmeshMerger`: decidir se entra. Ele uniria as camadas navegáveis, mas também esconderia sobreposições de navegação entre tiles
- Spawn e teleporte conferirem o ponto na malha do tamanho do inimigo (`map_get_closest_point` no mapa da faixa, ~4 µs, só no ponto final). Hoje a regra `spawn_clearance_radius` ≥ raio da faixa basta; avaliar no futuro se aparecer inimigo nascendo fora da sua malha (bordas de chão sem colisor)
- `NavmeshMerger`: a linha principal do log subiu de 119.5 ms (antes dos carros) para ~160–170 ms. É custo de carga, uma vez por fase; a causa não foi medida (mais tiles de colisão, ou a leitura e união). Medir se a carga incomodar
- Bake do navmesh e colisores que não são tiles: hoje o `NavmeshMerger` desconta só colisores de `TileMapLayer`. Rever no futuro se ele deve descontar também os de outros nós (objetos com corpo de colisão próprio), caso os inimigos precisem desviar deles
- `verify_connectivity` (`NavmeshMerger`) não serve para fases em ilhas: ele sorteia pares de pontos em todo o mapa e acusa como passagem perdida qualquer par em ilhas diferentes. Só imprime avisos, sem mudar o jogo. Decidir se adapta ou remove, e corrigir o conselho de `performance.md` ("rodar depois de editar o cenário")
- Desbloqueio de personagens via save
- Chamber: reinicializar a `LoadoutBar` na troca; retorno ao tocar chamber bloqueada; migração para `PlayerData`

## Sistemas de jogo

- Alcance de ataques com o tempo parado (boss, hitstop)
- Dano de projéteis já lançados fora de COMBAT: adiado
- XP coletado após a morte: adiado
- Powerups futuros que agem no tempo devem consultar a retenção
- Spawn: polígono de navegação vazio conta como chão em `_get_nav_layer_data()`. Sem efeito hoje; só importaria num tile com colisão parcial e centro livre
- EXPLORATION: torneira/freio/purga
- Rever a necessidade de `_guard_against_position_jump()`: foi um remendo para os saltos de posição dos inimigos, e esses saltos talvez viessem do sistema de navegação antigo (RVO), que não existe mais. Hipótese ainda não confirmada
- Knockback: rever o desalinhamento entre `Hurtbox` e `BodyCenter` nos inimigos. O acerto é detectado na `Hurtbox`, mas a direção do empurrão usa o `BodyCenter`. Tolerado por ora; o design ainda não está concluído
- Knockback recebido de um vizinho: o teto aplicado é o `max_knockback_magnitude` de quem empurra, não o de quem recebe. Um inimigo pesado não consegue recusar o empurrão da horda. Avaliar um conceito de massa no recebimento
- `enemy-steering.md`: rever "cheapest navigation lever" e os ~370 µs, medidos antes do `NavmeshMerger`. `performance.md` diz que `path_recalc_interval` não é alavanca de desempenho
- Prioridade no steering
- Forma do `is_combat_allowed()`
- Padronizar os menus: pause, game over e level up concluídos (mesmo modelo: `BUTTON_DELAY = 0.2` por menu, guard `_acting` travando os botões durante a hesitação, hesitação em código; saiu o node `Reload_Timer`; game over perdeu as vars mortas; no level up o guard é zerado em `_show_menu()` por causa da fila implícita). Base compartilhado (menu_base) ainda não feito; avaliar quando valer a pena
- Som ao cruzar portas: FEITO no código. room_door.gd e stage_door.gd ganham door_sound/_volume_db/_pitch_scale (grupo Audio) e tocam pelo pool (play_sound) no início de _cross (RoomDoor) e de _go (StageDoor). RoomDoor não troca de cena (duração livre); StageDoor exige som curto (cabe no escurecer antes do stop_all_sounds). Falta: usuário arrastar padlock_01.mp3 nas 2 cenas base (substituível por instância), testar e commit. Docs: doors.md atualizado
- Som de clique nos 3 menus: FEITO no código (plano enxuto, sem pista nova). Cada menu tem exports button_sound/_volume_db/_pitch_scale e toca pelo pool (play_sound) no clique, dentro de _delayed (pause/game over) e _on_option_pressed (level up). Toca com a árvore pausada; por ser curto, termina antes do stop_all_sounds da troca de cena (sobrevive ao restart/Main Menu). Falta: o usuário arrastar click_01.mp3 para os 3 (base de pause/game over = padrão, instância do stage pode trocar; level up só padrão), testar e commit. FUTURO: um som de UI LONGO que precise atravessar a troca de cena exigiria uma pista isenta do stop_all_sounds — não feito, criar só quando surgir
- Estilo das opções do level_up_menu está em sobrescritas inline (theme_override_styles com StyleBoxFlat como sub-recursos da cena, compartilhados pelas 3 opções), diferente de pause/game over que usam o tema externo ui/theme/menu01.tres. CONCLUÍDO: tema dedicado `ui/theme/level_up_options.tres` (Button styles normal/pressed/hover/focus) gere os 3 retângulos; sobrescrições inline removidas
- ESC e botão de pausa do controle durante o atraso de botão: pausam por outro caminho (InputManager), fora do guard botão a botão. Os dois funcionam igual no jogo; a solução futura resolve ambos
