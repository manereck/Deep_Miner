class_name ViewScale
extends RefCounted
## Escalas inteiras escolhidas pelo tamanho da janela (decisão 015).

const HUD_SIZE: Vector2 = Vector2(480, 270)  # menor área em que a interface cabe


## Pixels de tela por pixel de arte. visible_height é a altura mínima vista (180; com visor, 225 e 300).
static func camera(window: Vector2, visible_height: float) -> int:
	return maxi(floori(window.y / visible_height), 1)


static func hud(window: Vector2) -> int:
	return maxi(floori(minf(window.x / HUD_SIZE.x, window.y / HUD_SIZE.y)), 1)
