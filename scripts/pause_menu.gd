extends CanvasLayer

## PARTIDA para o menu principal: segundos da tela escurecendo sobre o menu
## de pausa. O clarear é do menu principal (SceneArrival dele).
const MAIN_MENU_DEPARTURE_FADE_SECONDS: float = 0.3

@onready var resume_btn: Button = $VBoxContainer/Resume_Btn
@onready var reload_timer: Timer = $Reload_Timer


func _ready() -> void:
	# Precisa continuar ativo mesmo com o jogo pausado
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

	# Escuta mudanças de estado do jogo
	GameStateGlobal.state_changed.connect(_on_game_state_changed)


func _on_game_state_changed(state: int) -> void:
	visible = state == GameStateGlobal.GameplayState.PAUSED

	if visible:
		resume_btn.grab_focus()


func _on_resume_btn_pressed() -> void:
	GameStateGlobal.resume_game()


func _on_restart_btn_pressed() -> void:
	reload_timer.start()


func _on_reload_timer_timeout() -> void:
	GameStateGlobal.restart_game()


func _on_main_menu_btn_pressed() -> void:
	# Pelo go_to_main_menu() (um go_to_scene()), nunca por troca crua: ele
	# detecta a árvore pausada, escurece com ela congelada, faz a limpeza e
	# esconde este menu ao sair do estado PAUSED.
	GameStateGlobal.go_to_main_menu(MAIN_MENU_DEPARTURE_FADE_SECONDS)


func _on_quit_btn_pressed() -> void:
	get_tree().quit()
