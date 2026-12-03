extends Node
class_name GameState

signal state_changed(new_state: int)

## Emitido quando uma troca de cena termina de clarear (fim do fade-in de
## chegada). Quem precisa começar "depois de a tela clarear" espera por ele
## — hoje, a pausa de início de fase do StageConfig.
signal scene_arrival_finished

enum GameplayState {
	COMBAT,
	UPGRADE,
	EXPLORATION,
	DIALOGUE,
	CUTSCENE,
	PAUSED,
	PLAYER_DEAD
}

var current_state: GameplayState = GameplayState.COMBAT
var previous_state: GameplayState = GameplayState.COMBAT

## true durante toda troca de cena (go_to_scene / restart_game), do gatilho até
## a tela clarear na cena nova. Bloqueia a pausa (ver pause_game) e uma
## segunda troca simultânea.
var _changing_scene: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


## Há uma troca de cena em andamento (do gatilho até o fim do fade-in)?
## Uma cena nova que pergunta isso no próprio _enter_tree() fica sabendo se
## chegou por troca (vai haver fade-in, e scene_arrival_finished) ou por
## F5/F6 direto (não vai).
func is_changing_scene() -> bool:
	return _changing_scene

# -------------------------------------------------
# STATE CONTROL
# -------------------------------------------------
func set_state(new_state: GameplayState) -> void:
	if current_state == new_state:
		return
	# PLAYER_DEAD é um estado terminal — só restart pode sair dele.
	# Impede que qualquer sistema (level up, pausa, etc.)
	# sobrescreva a morte acidentalmente.
	if current_state == GameplayState.PLAYER_DEAD:
		return
	previous_state = current_state
	current_state = new_state
	state_changed.emit(current_state)

# -------------------------------------------------
# PAUSE / RESUME
# -------------------------------------------------
func pause_game() -> void:
	if current_state == GameplayState.PAUSED:
		return
	if current_state == GameplayState.PLAYER_DEAD:
		return
	# Sem pausa durante uma troca de fase. Há um intervalo em que a cena antiga
	# já saiu da árvore e a nova ainda não entrou: não existe menu de pausa no
	# mundo, e o StageConfig da cena nova sobrescreveria PAUSED com o modo dela
	# deixando a árvore pausada — jogo congelado no preto, sem menu. Bloqueado
	# aqui, e não no InputManager, para valer para qualquer caminho de pausa.
	if _changing_scene:
		return
	previous_state = current_state
	current_state = GameplayState.PAUSED
	get_tree().paused = true
	state_changed.emit(current_state)

func resume_game() -> void:
	if current_state != GameplayState.PAUSED:
		return
	current_state = previous_state
	get_tree().paused = false
	state_changed.emit(current_state)

# -------------------------------------------------
# PLAYER DEAD
# -------------------------------------------------
func notify_player_dead() -> void:
	if current_state == GameplayState.PLAYER_DEAD:
		return
	previous_state = current_state
	current_state = GameplayState.PLAYER_DEAD
	state_changed.emit(current_state)

func show_game_over() -> void:
	# Centraliza o pause do game over no GameStateGlobal.
	# Chamado pelo game_over_menu após o delay de exibição.
	if current_state != GameplayState.PLAYER_DEAD:
		return
	get_tree().paused = true

# -------------------------------------------------
# COMBAT PERMISSION
# -------------------------------------------------
func is_combat_allowed() -> bool:
	# LISTA DE EXCLUSÃO: combate é permitido em tudo que NÃO está aqui.
	# Consequência a lembrar ao criar um estado novo (SHOP, BOSS_INTRO…):
	# ele nasce com combate LIBERADO até alguém acrescentá-lo a esta lista.
	# Foi o que aconteceu com EXPLORATION, declarado no enum e esquecido aqui.
	return current_state not in [
		GameplayState.PLAYER_DEAD,
		GameplayState.PAUSED,
		GameplayState.UPGRADE,
		GameplayState.CUTSCENE,
		GameplayState.DIALOGUE,
		GameplayState.EXPLORATION
	]

# -------------------------------------------------
# RESTART GAME
# -------------------------------------------------
## PARTIDA do restart: segundos da tela escurecendo (a partida é do jogo, não
## da fase). O clarear é o da chegada na fase: arrival_fade_seconds do
## PlayerSpawner dela, como em qualquer chegada.
const RESTART_DEPARTURE_FADE_SECONDS: float = 0.2

## Recarrega a fase atual, com fade. Mesmo caminho do go_to_scene(), com
## destino = a própria cena: quem aperta o botão (menu de pausa ou game over)
## é da cena e morre na recarga, então o dono da sequência é este autoload.
func restart_game() -> void:
	_go(
		func() -> Error: return get_tree().reload_current_scene(),
		RESTART_DEPARTURE_FADE_SECONDS,
		0.0,
		"restart"
	)

# -------------------------------------------------
# GO TO SCENE (toda troca de cena do jogo)
# -------------------------------------------------
## Troca para outra cena. TODA troca de cena do jogo passa por aqui (porta de
## fase, botão Main Menu; o restart pelo mesmo _go) — uma troca crua com
## change_scene_to_file() pula a limpeza, o fade e o bloqueio de pausa.
## Nome geral de propósito: não serve só a fases. (Evita change_scene(), que
## era a chamada da engine na Godot 3 e confundiria quem lê tutorial antigo.)
##
## Toda troca de cena é um RECOMEÇO: XP volta ao nível 1, spawn para, sons
## param, retenções somem. Vida cheia e ataques zerados vêm de graça — o
## PlayerSpawner da cena nova cria um jogador novo.
##
## NÃO força o modo de jogo: quem declara é o StageConfig da cena destino. Uma
## cena que não é fase (o menu) fica no COMBAT padrão do autoload.
##
## QUEM PARTE DECIDE O ESCURECER; ONDE SE CHEGA DECIDE O CLAREAR:
##   departure_fade_seconds — de quem chama (a porta, o botão).
##   O clarear vem do ponto de chegada da cena destino — PlayerSpawner numa
##   fase, SceneArrival numa cena sem jogador —, lido já com a cena no lugar.
##   fallback_arrival_fade_seconds vale só para destino sem nenhum dos dois.
##
## scene_path: uid:// (o @export_file da porta grava uid). A cena é carregada
## só agora — nada a carrega antecipadamente.
func go_to_scene(scene_path: String, departure_fade_seconds: float = 0.0, fallback_arrival_fade_seconds: float = 0.0) -> void:
	_go(
		func() -> Error: return get_tree().change_scene_to_file(scene_path),
		departure_fade_seconds,
		fallback_arrival_fade_seconds,
		scene_path
	)

## A sequência inteira, compartilhada por go_to_scene() e restart_game():
##   bloqueia pausa → sai de estado de menu → retém → escurece → (no escuro)
##   limpeza → retém de novo → troca → espera a cena nova → clareia → libera
##   o jogador → libera a pausa.
## Mora num autoload porque quem dispara (porta, menu) morre junto com a cena
## antiga no meio do caminho.
func _go(do_swap: Callable, departure_fade_seconds: float, fallback_arrival_fade_seconds: float, label: String) -> void:
	if _changing_scene:
		return  # uma troca por vez
	_changing_scene = true

	# Chamada com a ÁRVORE PAUSADA (menu de pausa, game over)? Então o fade
	# precisa escurecer mesmo pausado, senão o tween pausaria junto e nunca
	# andaria — a cena fica congelada sob o preto. Detectado aqui, e não
	# passado por quem chama, para nenhum chamador novo ter de lembrar.
	var from_paused: bool = get_tree().paused

	# Saindo de um estado de menu (PAUSED, PLAYER_DEAD): volta ao padrão antes
	# de escurecer. Isso esconde o menu de pausa e o de game over (os dois somem
	# ao ver um estado que não é o deles) e libera o StageConfig da cena nova,
	# que set_state() recusaria a partir de PLAYER_DEAD. Direto, e não via
	# set_state(), para contornar esse guard. A árvore segue pausada até a
	# limpeza.
	if current_state == GameplayState.PAUSED or current_state == GameplayState.PLAYER_DEAD:
		current_state = GameplayState.COMBAT
		previous_state = GameplayState.COMBAT
		state_changed.emit(current_state)

	# Retém já na cena antiga, enquanto escurece.
	HoldGlobal.hold(HoldGlobal.TRANSITION, "%s (saída)" % label)
	await FadeGlobal.fade_out(departure_fade_seconds, from_paused)

	await _swap_scene_in_dark(do_swap, fallback_arrival_fade_seconds, label)

# -------------------------------------------------
# A METADE NO ESCURO (de _go)
# -------------------------------------------------
## Chamada com a tela JÁ preta e _changing_scene JÁ ligado:
##   limpeza → retém de novo → troca → espera a cena nova → clareia → libera.
## do_swap: a troca em si (change_scene_to_file ou reload_current_scene).
func _swap_scene_in_dark(do_swap: Callable, fallback_arrival_fade_seconds: float, label: String) -> void:
	# A limpeza zera TODAS as retenções (inclusive a da saída). Por isso a
	# retenção da chegada é pedida de novo logo depois — senão o jogador
	# ficaria livre durante a troca no escuro.
	#
	# SCENE_ARRIVAL, e não só TRANSITION: retém também o INÍCIO dos ataques.
	# O AttackController da cena nova nasce com a retenção já ativa e só liga
	# os timers quando ela for devolvida, no fim do fade-in.
	_end_current_scene()
	var hold_id: int = HoldGlobal.hold(HoldGlobal.SCENE_ARRIVAL, "%s (chegada)" % label)

	var old_scene: Node = get_tree().current_scene
	var err: Error = do_swap.call()
	if err != OK:
		push_error("GameState: troca de cena falhou (%s, erro %d). A cena atual continua; tela, jogador e pausa liberados." % [label, err])
		HoldGlobal.release(hold_id)
		FadeGlobal.clear()
		_changing_scene = false
		return

	# A troca é adiada pela Godot. Espera até a cena nova estar de fato no
	# lugar — por comparação, e não por contagem de frames, que dependeria de
	# detalhe de versão da engine. Vale também para reload: a cena recarregada
	# é uma instância NOVA, diferente da antiga.
	while get_tree().current_scene == null or get_tree().current_scene == old_scene:
		await get_tree().process_frame

	# O clarear é de ONDE SE CHEGA: lido da cena nova, já no lugar.
	await FadeGlobal.fade_in(_arrival_fade_seconds(fallback_arrival_fade_seconds))
	# Antes de liberar: quem espera este sinal (StageConfig) já tem a própria
	# retenção pedida, então não sobra nenhum frame solto entre as duas.
	scene_arrival_finished.emit()
	HoldGlobal.release(hold_id)
	_changing_scene = false

## Clarear da chegada: o arrival_fade_seconds do PONTO DE CHEGADA da cena
## atual, nesta ordem:
##   PlayerSpawner (fase) → SceneArrival (cena sem jogador: menu, título)
##   → fallback de quem pediu a troca, com aviso.
## Lido NA HORA, e não avisado antes pela cena: um valor guardado neste
## autoload sobreviveria à troca e vazaria para a próxima cena.
func _arrival_fade_seconds(fallback: float) -> float:
	var scene: Node = get_tree().current_scene
	var spawner: PlayerSpawner = _find_first(scene, func(n): return n is PlayerSpawner)
	if spawner:
		return spawner.arrival_fade_seconds
	var arrival: SceneArrival = _find_first(scene, func(n): return n is SceneArrival)
	if arrival:
		return arrival.arrival_fade_seconds
	push_warning("GameState: a cena '%s' não tem PlayerSpawner nem SceneArrival. Clareou com %.2f s (reserva de quem pediu a troca). Instancie entities/stage_parts/scene_arrival.tscn para ela decidir o próprio clarear." % [
		scene.scene_file_path.get_file() if scene else "?", fallback
	])
	return fallback

## Primeiro nó de `node` (ele incluído) que passa em `test`, ou null.
func _find_first(node: Node, test: Callable) -> Node:
	if node == null:
		return null
	if test.call(node):
		return node
	for child in node.get_children():
		var found: Node = _find_first(child, test)
		if found:
			return found
	return null

# -------------------------------------------------
# MAIN MENU (todo caminho para o menu principal)
# -------------------------------------------------
## Único lugar que conhece a cena do menu principal. Quem leva ao menu (game
## over, menu de pausa) chama go_to_main_menu() com o PRÓPRIO escurecer; o
## clarear é do menu, pelo SceneArrival dele.
const MAIN_MENU_SCENE: String = "uid://dfacry0fayx68"  # uid = ui/main_menu.tscn

## Vai ao menu principal. departure_fade_seconds: o escurecer de quem chama.
## Funciona com a árvore pausada (menu de pausa, game over), como todo
## go_to_scene().
func go_to_main_menu(departure_fade_seconds: float) -> void:
	go_to_scene(MAIN_MENU_SCENE, departure_fade_seconds)

# -------------------------------------------------
# LIMPEZA COMPARTILHADA (toda troca de cena, via _go)
# -------------------------------------------------
## Tudo que pertence à cena que está saindo e sobreviveria a ela. Corrigido
## aqui, vale para os dois caminhos de troca de cena.
func _end_current_scene() -> void:
	# 1) SILENCIAR ANTES DE DESPAUSAR. Sons da própria cena — o hit e a morte
	# do jogador, a música da fase — não estão no pool do AudioManager. Se o
	# jogo estava pausado no meio de um deles, despausar o faria tocar de novo
	# pelos milissegundos que a cena antiga ainda vive (a troca só acontece no
	# fim do frame): era o "soluço" do ouch ao reiniciar pelo menu de pausa.
	_silence_scene_audio()
	# Os players do pool são filhos do AudioManager (autoload): sobrevivem à
	# troca e continuariam tocando o som de um ataque que nem existe mais.
	if AudioManagerGlobal:
		AudioManagerGlobal.stop_all_sounds()

	# 2) Só agora despausa.
	get_tree().paused = false

	# 3) Estado de partida que mora em autoloads.
	if XPManagerGlobal:
		XPManagerGlobal.reset()
	if SpawnManagerGlobal:
		SpawnManagerGlobal.stop_spawning()
	# Guarda referências a inimigos da cena que está saindo.
	if TargetTrackerGlobal:
		TargetTrackerGlobal.clear_recent_targets()
	# Um pedido de retenção cujo dono morre com a cena nunca seria devolvido,
	# e o jogador nasceria congelado na cena seguinte.
	if HoldGlobal:
		HoldGlobal.clear()


## Para todo AudioStreamPlayer/2D da cena atual. Pega também os criados por
## código (owned = false), como o audio_hit e o audio_death do PlayerBase. Não
## toca na lógica do som de dano — só garante silêncio na saída da cena.
func _silence_scene_audio() -> void:
	var scene: Node = get_tree().current_scene
	if not scene:
		return
	for player in scene.find_children("*", "AudioStreamPlayer", true, false):
		player.stop()
	for player in scene.find_children("*", "AudioStreamPlayer2D", true, false):
		player.stop()

# -------------------------------------------------
# PLAYER HEALTH
# -------------------------------------------------
signal player_health_changed(current: float, max: float)

var player_max_health: float = 100.0
var player_health: float = 100.0

func register_player(max_health: float) -> void:
	player_max_health = max_health
	player_health = max_health
	player_health_changed.emit(player_health, player_max_health)

func apply_damage(amount: float) -> void:
	if current_state == GameplayState.PLAYER_DEAD:
		return
	player_health = max(player_health - amount, 0.0)
	player_health_changed.emit(player_health, player_max_health)
	if player_health <= 0:
		notify_player_dead()

func heal(amount: float) -> void:
	if current_state == GameplayState.PLAYER_DEAD:
		return
	var actual_heal := minf(amount, player_max_health - player_health)
	player_health = minf(player_health + amount, player_max_health)
	player_health_changed.emit(player_health, player_max_health)
	print("❤️ Heal: +%.0f HP (%.0f/%.0f)" % [actual_heal, player_health, player_max_health])
