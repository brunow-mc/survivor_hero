extends CanvasLayer

## PARTIDA para o menu principal: segundos da tela escurecendo sobre o menu
## de pausa. O clarear é do menu principal (SceneArrival dele).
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

@onready var resume_btn: Button = $VBoxContainer/Resume_Btn

## Um botão por vez: ligado no primeiro clique, trava os demais durante a
## hesitação. Zerado ao reabrir o menu (senão um menu reaberto nasceria com
## os botões mortos). NÃO cobre ESC / botão de pausa do controle, que pausam
## por outro caminho (InputManager) — pendência.
var _acting: bool = false


func _ready() -> void:
	# Precisa continuar ativo mesmo com o jogo pausado.
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	GameStateGlobal.state_changed.connect(_on_game_state_changed)


func _on_game_state_changed(state: int) -> void:
	visible = state == GameStateGlobal.GameplayState.PAUSED
	if visible:
		_acting = false
		resume_btn.grab_focus()


# -------------------------------------------------
# AÇÃO DOS BOTÕES
# Toda ação passa por _delayed: trava os outros botões, espera a hesitação e
# age. O timer marca COM A ÁRVORE PAUSADA (padrão de create_timer), preciso
# aqui porque o menu de pausa roda com get_tree().paused = true.
# -------------------------------------------------
func _delayed(action: Callable) -> void:
	if _acting:
		return
	_acting = true
	if button_sound:
		AudioManagerGlobal.play_sound(button_sound, button_sound_volume_db, button_sound_pitch_scale)
	await get_tree().create_timer(BUTTON_DELAY).timeout
	action.call()


func _on_resume_btn_pressed() -> void:
	_delayed(GameStateGlobal.resume_game)


func _on_restart_btn_pressed() -> void:
	_delayed(GameStateGlobal.restart_game)


func _on_main_menu_btn_pressed() -> void:
	# Pelo go_to_main_menu() (um go_to_scene()): detecta a árvore pausada,
	# escurece congelado, limpa e esconde este menu ao sair de PAUSED.
	_delayed(GameStateGlobal.go_to_main_menu.bind(MAIN_MENU_DEPARTURE_FADE_SECONDS))


func _on_quit_btn_pressed() -> void:
	_delayed(get_tree().quit)
