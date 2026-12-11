extends CanvasLayer

## Espera entre a derrota e o menu aparecer (segundos). NÃO é atraso de botão:
## é o tempo entre o player morrer e esta tela surgir. Mantido como está.
@export var game_over_delay: float = 2.5

## PARTIDA para o menu principal: segundos da tela escurecendo sobre o game
## over. O clarear é do menu (SceneArrival dele).
const MAIN_MENU_DEPARTURE_FADE_SECONDS: float = 0.2

## Hesitação entre clicar num botão e a ação acontecer (segundos). Vale para
## TODOS os botões deste menu. Curto de propósito: nos botões que trocam de
## cena ele SOMA ao escurecer da transição. Cada menu tem a sua constante.
const BUTTON_DELAY: float = 0.3

## Som do clique dos botões. Tocado pelo pool do AudioManager: soa com a
## árvore pausada e, sendo curto, termina antes da limpeza de cena, então
## sobrevive ao restart/Main Menu. Padrão na cena base; a instância do stage
## pode substituir. Vazio = sem som.
@export_group("Audio")
@export var button_sound: AudioStream
@export var button_sound_volume_db: float = 0.0
@export var button_sound_pitch_scale: float = 1.0

@onready var restart_btn: Button = $VBoxContainer/Restart_Btn

## Um botão por vez: ligado no primeiro clique, trava os demais durante a
## hesitação. Zerado ao mostrar o menu. NÃO cobre ESC / botão de pausa do
## controle, que pausam por outro caminho (InputManager) — pendência.
var _acting: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	GameStateGlobal.state_changed.connect(_on_game_state_changed)


func _on_game_state_changed(state: int) -> void:
	if state == GameStateGlobal.GameplayState.PLAYER_DEAD:
		_show_game_over_delayed()
	else:
		visible = false


func _show_game_over_delayed() -> void:
	# Timer com process_always FALSE: a árvore AINDA não está pausada (a morte
	# acontece em jogo), então ele marca normalmente. O de _delayed é o oposto.
	await get_tree().create_timer(game_over_delay, false).timeout

	visible = true
	_acting = false
	GameStateGlobal.show_game_over()  # via GameStateGlobal em vez de get_tree().paused diretamente
	restart_btn.grab_focus()


# -------------------------------------------------
# AÇÃO DOS BOTÕES
# Toda ação passa por _delayed: trava os outros botões, espera a hesitação e
# age. O timer marca COM A ÁRVORE PAUSADA (padrão de create_timer), preciso
# aqui porque o game over pausa a árvore ao aparecer (show_game_over).
# -------------------------------------------------
func _delayed(action: Callable) -> void:
	if _acting:
		return
	_acting = true
	if button_sound:
		AudioManagerGlobal.play_sound(button_sound, button_sound_volume_db, button_sound_pitch_scale)
	await get_tree().create_timer(BUTTON_DELAY).timeout
	action.call()


func _on_restart_btn_pressed() -> void:
	_delayed(GameStateGlobal.restart_game)


func _on_main_menu_btn_pressed() -> void:
	# Pelo go_to_main_menu() (um go_to_scene()): detecta a árvore pausada,
	# escurece congelado, faz a limpeza (o estado deixa de ser PLAYER_DEAD) e
	# despausa na ordem certa. Nunca por troca crua.
	_delayed(GameStateGlobal.go_to_main_menu.bind(MAIN_MENU_DEPARTURE_FADE_SECONDS))


func _on_quit_btn_pressed() -> void:
	_delayed(get_tree().quit)
