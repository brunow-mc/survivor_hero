extends Node
class_name SceneArrival

# =================================================
# SCENE ARRIVAL
# =================================================
# Ponto de chegada de uma cena SEM jogador (menu principal, título,
# créditos). Diz quanto tempo a tela leva para clarear quando se chega nela.
#
# QUEM PARTE DECIDE O ESCURECER; ONDE SE CHEGA DECIDE O CLAREAR. Numa fase,
# o ponto de chegada é o PlayerSpawner (arrival_fade_seconds dele). Numa cena
# sem jogador não há PlayerSpawner — esta peça faz esse papel. O
# GameStateGlobal procura, na cena nova e ainda no escuro: PlayerSpawner →
# SceneArrival → o fallback de quem chamou.
#
# É um Node simples: não desenha, não tem posição, só guarda o número.
# Instanciar em qualquer lugar da cena. Calibrar na INSTÂNCIA, nunca na cena
# base (vazaria para todas as cenas que a usam).
# =================================================

@export_group("Transition")
## CHEGADA: segundos da tela clareando quando se chega nesta cena.
## 0 = corte seco.
@export_range(0.0, 5.0, 0.05, "suffix:s") var arrival_fade_seconds: float = 0.3
