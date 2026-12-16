extends Area2D
class_name StageDoor

# =================================================
# STAGE DOOR
# =================================================
# Porta de FASE: troca de CENA. Diferente da room_door, que só move o jogador
# dentro da mesma cena.
#
# Trocar de cena é sempre RECOMEÇO (vida cheia, nível 1, só o ataque
# primário) — a limpeza é a de GameStateGlobal.go_to_scene(). Continuidade só
# existe dentro de uma cena; por isso as duas portas são cenas separadas: uma
# porta de sala configurada por engano como porta de fase apagaria o progresso
# do jogador no meio da fase.
#
# MÃO ÚNICA por natureza: não há porta parceira. Quem chega numa fase nova
# aparece no PlayerSpawner dela.
#
# DESTINO COMO TEXTO (@export_file), não como PackedScene: assim a fase
# destino só é lida do disco quando o jogador toca a porta. Com PackedScene,
# a safe house carregaria junto todas as fases para onde tem porta, e safe
# house ↔ fase apontando uma para a outra seria uma dependência circular que a
# Godot não consegue carregar.
#
# SEQUÊNCIA: toda dentro de GameStateGlobal.go_to_scene() — bloquear pausa,
# reter, escurecer, trocar, clarear, liberar. Esta porta só detecta o jogador
# e passa o destino e o tempo de escurecer: ela morre junto com a cena antiga no meio
# do caminho, e um autoload sobrevive à troca.
# =================================================

## Cena de fase para onde esta porta leva. Escolha o arquivo .tscn no
## Inspector.
@export_file("*.tscn") var destination: String = ""

# QUEM PARTE DECIDE O ESCURECER; ONDE SE CHEGA DECIDE O CLAREAR. Esta porta
# só parte: o clarear é do PlayerSpawner da fase de destino
# (arrival_fade_seconds). Calibrar na INSTÂNCIA, nunca na cena base.
@export_group("Transition")
## PARTIDA: segundos da tela escurecendo quando o jogador toca esta porta,
## ainda na cena atual. 0 = corte seco.
@export_range(0.0, 5.0, 0.05, "suffix:s") var departure_fade_seconds: float = 0.7

## Som ao cruzar a porta. Pelo pool do AudioManager; curto, cabe no escurecer
## da cena de saída (antes do stop_all_sounds da troca). Padrão na cena base;
## a instância do stage pode substituir. Vazio = sem som.
@export_group("Audio")
@export var door_sound: AudioStream
@export var door_sound_volume_db: float = 0.0
@export var door_sound_pitch_scale: float = 1.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_validate_setup()


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("Player"):
		return
	if destination.is_empty():
		return  # já avisado em _validate_setup()
	if HoldGlobal.is_held(HoldGlobal.Scope.PLAYER_INPUT):
		return  # já há uma travessia (ou outra retenção) em andamento
	_go()


func _go() -> void:
	if door_sound:
		AudioManagerGlobal.play_sound(door_sound, door_sound_volume_db, door_sound_pitch_scale)
	print("🚪 StageDoor: '%s' → %s" % [name, destination])
	GameStateGlobal.go_to_scene(destination, departure_fade_seconds)


func _validate_setup() -> void:
	if destination.is_empty():
		push_warning("StageDoor '%s': sem destino. Tocar a porta não faz nada. Escolha a cena no campo Destination do Inspector." % name)
		return
	if not ResourceLoader.exists(destination):
		push_warning("StageDoor '%s': o destino '%s' não existe (arquivo apagado ou movido por fora da Godot?). Escolha a cena de novo no Inspector." % [name, destination])
