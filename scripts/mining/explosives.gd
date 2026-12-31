class_name Explosives
extends RefCounted
## Pavios acesos e efeito da explosão, sem nós.

const BLAST_RADIUS: float = 2.5  # tiles quebrados em terra e pedra
const SOFT: float = 5.0  # resistência da pedra comum: até aqui, a força é total
const RESISTANCE: float = 0.35  # quanto a força cai em blocos mais duros
const HURT_RADIUS: float = 3.5  # tiles que ferem
const MAX_DAMAGE: float = 110.0
const MIN_DAMAGE: float = 70.0
const CHAIN_FUSE: float = 0.3

var _fuses: Dictionary[Vector2i, float] = {}


func ignite(cell: Vector2i, fuse: float) -> bool:
	if _fuses.has(cell):
		return false
	_fuses[cell] = fuse
	return true


func is_lit(cell: Vector2i) -> bool:
	return _fuses.has(cell)


func lit_cells() -> Array[Vector2i]:
	return _fuses.keys()


## Devolve as dinamites que explodem neste quadro.
func tick(delta: float) -> Array[Vector2i]:
	var done: Array[Vector2i] = []
	for cell: Vector2i in _fuses.keys():
		_fuses[cell] -= delta
		if _fuses[cell] <= 0.0:
			done.append(cell)
			_fuses.erase(cell)
	return done


static func cells_in_blast(center: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	var reach: int = ceili(BLAST_RADIUS)
	for y: int in range(-reach, reach + 1):
		for x: int in range(-reach, reach + 1):
			if Vector2(x, y).length() <= BLAST_RADIUS:
				result.append(center + Vector2i(x, y))
	return result


## Quanto mais duro o bloco, mais perto da dinamite ele precisa estar para quebrar.
static func reach(max_health: float) -> float:
	return BLAST_RADIUS * pow(SOFT / maxf(max_health, SOFT), RESISTANCE)


static func breaks(center: Vector2i, cell: Vector2i, max_health: float) -> bool:
	return Vector2(cell - center).length() <= reach(max_health)


## distance em tiles, do centro da explosão ao centro do jogador.
static func damage_at(distance: float) -> int:
	if distance > HURT_RADIUS:
		return 0
	return roundi(lerpf(MAX_DAMAGE, MIN_DAMAGE, distance / HURT_RADIUS))
