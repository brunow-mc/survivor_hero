extends CanvasLayer

@export var game_over_delay: float = 2.5

const MAIN_MENU_SCENE: String = "uid://dfacry0fayx68"  # uid = ui/main_menu.tscn

## Fades ao ir para o menu principal (segundos). PARTIDA: a tela escurecendo
## sobre o game over. CHEGADA: o menu não tem PlayerSpawner, então este é o
## clarear usado (o fallback de go_to_scene).
const MAIN_MENU_DEPARTURE_FADE_SECONDS: float = 0.3
const MAIN_MENU_ARRIVAL_FADE_SECONDS: float = 0.3

@onready var restart_btn: Button = $CenterContainer/VBoxContainer/Restart_Btn
@onready var main_menu_btn: Button = $CenterContainer/VBoxContainer/MainMenu_Btn
@onready var quit_btn: Button = $CenterContainer/VBoxContainer/Quit_Btn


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
	await get_tree().create_timer(game_over_delay, false).timeout

	visible = true
	GameStateGlobal.show_game_over()  # via GameStateGlobal em vez de get_tree().paused diretamente
	restart_btn.grab_focus()


# ------------------------
# BUTTONS
# ------------------------

func _on_restart_btn_pressed() -> void:
	GameStateGlobal.restart_game()


func _on_main_menu_btn_pressed() -> void:
	# Pelo go_to_scene(), nunca por change_scene_to_file() cru: a troca crua
	# pulava a limpeza (spawn seguia ligado, sons atravessavam, o estado
	# continuava PLAYER_DEAD) e o bloqueio de pausa. Não despausa à mão: o
	# go_to_scene() detecta a árvore pausada, escurece com ela congelada e
	# despausa na ordem certa.
	GameStateGlobal.go_to_scene(MAIN_MENU_SCENE, MAIN_MENU_DEPARTURE_FADE_SECONDS, MAIN_MENU_ARRIVAL_FADE_SECONDS)


func _on_quit_btn_pressed() -> void:
	get_tree().quit()
