extends CanvasLayer

# ======================================
# ÁUDIO
# ======================================
@export_group("Audio")
@export var level_up_sound: AudioStream
@export var level_up_sound_volume_db: float = 0.0
@export var level_up_sound_pitch_scale: float = 1.0

## Som do clique das opções. Tocado pelo pool do AudioManager: soa com a
## árvore pausada e sobrevive ao menu sumir. Só o padrão da cena (o level up
## não é instanciado por stage). Vazio = sem som.
@export var button_sound: AudioStream
@export var button_sound_volume_db: float = 0.0
@export var button_sound_pitch_scale: float = 1.0

# Referências aos botões
@onready var option1: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/OptionsContainer/Option1
@onready var option2: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/OptionsContainer/Option2
@onready var option3: Button = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/OptionsContainer/Option3

# Array de referências para facilitar acesso
var option_buttons: Array[Button] = []

# Dados das opções atuais
var current_options: Array = []

## Hesitação entre clicar numa opção e a escolha valer (segundos). Vale para
## todas as opções. Aqui não há fade nem troca de cena: é só um respiro antes
## de o menu fechar e o jogo despausar. Mesmo padrão dos menus de pausa e game
## over.
const BUTTON_DELAY: float = 0.3

## Uma opção por vez: ligado no primeiro clique, trava as demais durante a
## hesitação. Zerado em _show_menu() — OBRIGATÓRIO aqui, porque uma escolha
## pode conceder outro nível e reabrir o menu na hora (fila implícita); sem
## zerar, o menu reaberto nasceria com as opções mortas.
var _acting: bool = false

signal option_selected(option_index: int)

func _ready() -> void:
	# Configura process_mode para continuar ativo mesmo com jogo pausado
	process_mode = Node.PROCESS_MODE_ALWAYS

	# Inicialmente invisível
	visible = false

	# Monta array de botões
	option_buttons = [option1, option2, option3]

	# Conecta ao sinal do LevelUpManager
	LevelUpManagerGlobal.upgrade_options_ready.connect(_on_upgrade_options_ready)

func _input(event: InputEvent) -> void:
	"""Bloqueia ESC/Pause quando menu está visível"""
	if not visible:
		return

	# Se menu está visível, consumir input de pause (ESC)
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()

func _on_upgrade_options_ready(options: Array) -> void:
	"""Chamado quando o LevelUpManager prepara as opções de upgrade"""
	current_options = options
	_populate_options()
	_show_menu()

func _populate_options() -> void:
	"""Preenche botões com dados vindos dos Resources"""
	for i in range(3):
		if i >= current_options.size():
			option_buttons[i].visible = false
			continue

		var option = current_options[i]
		var button = option_buttons[i]
		button.visible = true

		# Referências aos labels
		var name_label = button.get_node("HBoxContainer/TextContainer/NameLabel")
		var desc_label = button.get_node("HBoxContainer/TextContainer/DescLabel")
		var icon_rect = button.get_node("HBoxContainer/IconPlaceholder")

		# Lê display_name e description direto do dicionário
		name_label.text = option.display_name
		desc_label.text = option.description.replace("\\n", "\n")

		# exibe ícone se disponível
		if option.has("icon") and option.icon != null:
			icon_rect.texture = option.icon
			icon_rect.visible = true
		else:
			icon_rect.texture = null
			icon_rect.visible = false

func _show_menu() -> void:
	"""Exibe o menu (jogo já está pausado pelo LevelUpManager)"""
	if level_up_sound:
		AudioManagerGlobal.play_sound(level_up_sound, level_up_sound_volume_db, level_up_sound_pitch_scale)

	visible = true
	_acting = false

	# Dá foco no primeiro botão para navegação por teclado
	option1.grab_focus()

func _on_option_pressed(option_index: int) -> void:
	"""Chamado quando um botão é clicado"""
	if option_index < 0 or option_index >= current_options.size():
		return
	if _acting:
		return  # já há uma escolha em curso; as outras opções ficam travadas
	_acting = true

	if button_sound:
		AudioManagerGlobal.play_sound(button_sound, button_sound_volume_db, button_sound_pitch_scale)

	# Hesitação curta. O timer marca COM A ÁRVORE PAUSADA (padrão de
	# create_timer), preciso aqui porque o menu roda com o jogo pausado.
	await get_tree().create_timer(BUTTON_DELAY).timeout

	# Esconde ANTES de emitir: se a escolha conceder outro level
	# (fila implícita), o novo menu reabre sincronamente DURANTE o
	# emit — esconder depois apagaria o menu recém-aberto.
	_hide_menu()

	# Emite sinal com a escolha
	option_selected.emit(option_index)

func _hide_menu() -> void:
	"""Esconde o menu (LevelUpManager vai despausar)"""
	visible = false
