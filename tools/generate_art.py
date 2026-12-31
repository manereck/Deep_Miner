"""Desenha toda a pixel art do jogo. Uso: python tools/generate_art.py (precisa de Pillow).

A saída é determinística: rodar de novo sem mudar nada gera os mesmos arquivos.
"""
import base64
import re
import struct
import math
import random
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent / "assets"
T = 16
OUTLINE = "#17121f"


def rgba(color, alpha=255):
    color = color.lstrip("#")
    return tuple(int(color[i:i + 2], 16) for i in (0, 2, 4)) + (alpha,)


def new(w, h):
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


def save(image, name):
    path = ROOT / "sprites" / name
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path)


def strip(frames):
    w, h = frames[0].size
    sheet = new(w * len(frames), h)
    for i, frame in enumerate(frames):
        sheet.paste(frame, (i * w, 0))
    return sheet


def outline(image, color=OUTLINE):
    """Contorno de 1 px em volta do que é opaco."""
    w, h = image.size
    out = image.copy()
    for y in range(h):
        for x in range(w):
            if image.getpixel((x, y))[3]:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if 0 <= x + dx < w and 0 <= y + dy < h and image.getpixel((x + dx, y + dy))[3]:
                    out.putpixel((x, y), rgba(color))
                    break
    return out


# --- Blocos -----------------------------------------------------------------

def ground(rng, base, dark, light, deep, clumps=7):
    """Textura de terreno sem emenda visível: manchas que dão a volta nas bordas."""
    img = Image.new("RGBA", (T, T), rgba(base))
    for color, amount in ((dark, clumps), (light, clumps - 2)):
        for _ in range(amount):
            x, y = rng.randrange(T), rng.randrange(T)
            for dx, dy in ((0, 0), (1, 0), (2, 0), (0, 1), (1, 1))[:rng.randint(2, 5)]:
                img.putpixel(((x + dx) % T, (y + dy) % T), rgba(color))
    # Sombra irregular embaixo e à direita: dá para contar os blocos sem uma grade dura.
    for i in range(T):
        if rng.random() < 0.7:
            img.putpixel((i, T - 1), rgba(deep))
        if rng.random() < 0.55:
            img.putpixel((T - 1, i), rgba(deep))
        if rng.random() < 0.3:
            img.putpixel((i, 0), rgba(light))
    return img


def dirt(rng):
    img = ground(rng, "#8a5638", "#744630", "#9f6a45", "#5f3828")
    for _ in range(2):
        x, y = rng.randint(2, 12), rng.randint(2, 12)
        ImageDraw.Draw(img).line([(x, y), (x + 1, y)], fill=rgba("#b98a62"))
    return img


def stone(rng):
    img = ground(rng, "#6d7183", "#5b5e70", "#80869a", "#484a5b", 5)
    draw = ImageDraw.Draw(img)
    x, y = rng.randint(1, 6), rng.randint(3, 11)
    draw.line([(x, y), (x + 4, y), (x + 5, y + 1), (x + 8, y + 1)], fill=rgba("#4f5263"))
    draw.line([(x, y + 1), (x + 4, y + 1)], fill=rgba("#8b91a6"))
    return img


# Pedaços de minério por tamanho: grande (1 no bloco), médio (2) e pequeno (3 ou 4).
PIECES = {
    "coal": (["..####.|.######|#######|#######|.#####.|..###..", "###....|#####..|#######|.######|.######|...###.", "..###...|.######.|########|.#######|..####.."],
             [".###.|#####|#####|.####|..##.", "####.|#####|.####|.###.", "..##.|.####|#####|####."],
             [".##.|####|####|.##.", "###.|####|.###", ".###|####|##.."]),
    # Cobre bruto: caroços arredondados. Ferro bruto: lascas de pedra, mais angulosas.
    "copper": (["..##....|.#####..|#######.|########|.#######|..##.##.", "...##..|.#####.|#######|#######|.######|..###..", ".##.###.|########|########|.######.|..####.."],
               [".##..|####.|#####|.####|..##.", ".###.|#####|####.|.##..", "..##|.###|####|####|.##."],
               [".##.|####|.###", "##.|###|###|.#.", ".##|###|##."]),
    "iron": (["...###..|.######.|########|########|.#######|..####..", ".####...|#######.|########|########|.######.|...###..", "....###.|..######|########|#######.|######..|.###...."],
             ["..##.|#####|#####|####.|.##..", ".###.|#####|#####|..###", "###..|#####|#####|.###."],
             [".##.|####|####|##..", "###.|####|.###", "..##|####|####|.##."]),
    "quartz": (["...#..|..##..|..###.|.####.|.#####|######|######|.####.|..##..", "..#....|.##..#.|.###.##|####.##|#######|.######|..####."],
               [".#..|.##.|####|####|####|.##.|.##.", "..#.|.##.|.###|####|###.|##..", ".#..|.##.|.###|####|.###|..##"],
               [".#.|##.|###|###|.##", ".##|.##|###|##.|##.", ".#.|.##|###|###|.#."]),
}


def shaded(mask, dark, mid, light, sideways=False, spots=None, rng=None):
    """Luz vem de cima; nos cristais, da esquerda, para parecerem facetas."""
    rows = mask.split("|")
    img = new(len(rows[0]), len(rows))
    solid = lambda x, y: 0 <= y < len(rows) and 0 <= x < len(rows[0]) and rows[y][x] == "#"
    for y in range(len(rows)):
        for x in range(len(rows[0])):
            if solid(x, y):
                lit, shade = (solid(x - 1, y), solid(x + 1, y)) if sideways else (solid(x, y - 1), solid(x, y + 1))
                color = light if not lit else dark if not shade else mid
                if spots and rng.random() < 0.34:
                    color = rng.choice(spots)  # pintas do minério bruto
                img.putpixel((x, y), rgba(color))
    return img


def scatter(rng, pieces):
    """Espalha os pedaços com contorno, sem encostar um no outro, para dar para contar."""
    while True:
        taken, layer = set(), new(T, T)
        for piece in pieces:
            for _ in range(60):
                x, y = rng.randint(1, T - 1 - piece.width), rng.randint(1, T - 1 - piece.height)
                near = {(x + px + dx, y + py + dy) for px in range(piece.width) for py in range(piece.height) if piece.getpixel((px, py))[3]
                        for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1))}
                if not near & taken:
                    taken |= near
                    if len(pieces) < 4:  # sobra pedra entre os contornos
                        taken |= {(a + dx, b + dy) for a, b in near for dx in (-1, 0, 1) for dy in (-1, 0, 1)}
                    layer.alpha_composite(piece, (x, y))
                    break
            else:
                break
        else:
            return outline(layer, "#2b2a3a")


def ore(kind, dark, mid, light, spots=None):
    def make(rng, amount):
        img = stone(rng)
        size = min(amount, 3) - 1
        pieces = []
        for mask in rng.sample(PIECES[kind][size] * 2, amount):
            piece = shaded(mask, dark, mid, light, kind == "quartz", spots, rng)
            pieces.append(piece.transpose(Image.Transpose.FLIP_LEFT_RIGHT) if rng.random() < 0.5 else piece)
        img.alpha_composite(scatter(rng, pieces))
        return img
    return make


def jump_crystal(draw, dark, mid, light):
    """Irmão do cristal de mineração, com as pontas viradas para cima, como uma seta."""
    for flip in (False, True):
        side = lambda points: [(15 - x if flip else x, y) for x, y in points]
        draw.polygon(side([(6, 5), (1, 10), (1, 13), (6, 10)]), fill=rgba(dark if flip else mid))
        draw.line(side([(5, 5), (1, 9)]), fill=rgba(mid if flip else light))
    draw.polygon([(7, 1), (8, 1), (11, 7), (8, 14), (7, 14), (4, 7)], fill=rgba(mid))
    draw.line([(7, 1), (4, 7)], fill=rgba(light))
    draw.line([(10, 8), (8, 14)], fill=rgba(dark))
    draw.rectangle([7, 6, 8, 7], fill=rgba("#ffffff"))


def crystal(facing_up, dark, mid, light):
    """Cristais que brilham: setas para cima (impulso) ou pontas cruzadas (mineração)."""
    def make(rng):
        img = Image.new("RGBA", (T, T), rgba("#2c2647"))
        base = ground(rng, "#372f58", "#2c2647", "#463c6e", "#211c38", 5)
        img.alpha_composite(base)
        layer = new(T, T)
        draw = ImageDraw.Draw(layer)
        if facing_up:
            jump_crystal(draw, dark, mid, light)
        else:
            draw.polygon([(7, 1), (8, 1), (10, 7), (8, 14), (7, 14), (5, 7)], fill=rgba(mid))
            draw.polygon([(1, 7), (7, 5), (14, 7), (14, 8), (7, 10), (1, 8)], fill=rgba(mid))
            draw.line([(7, 1), (5, 7)], fill=rgba(light))
            draw.line([(1, 7), (6, 5)], fill=rgba(light))
            draw.rectangle([7, 7, 8, 8], fill=rgba("#ffffff"))
            draw.line([(9, 9), (8, 14)], fill=rgba(dark))
        img.alpha_composite(outline(layer, "#17121f"))
        return img
    return make


# --- Golden: um estilo de pedra por entrada; GOLDEN_STYLE escolhe o que vai para o jogo. ---
# Cores do bloco (base, escuro, claro, sombra), enfeite, cores do enfeite e cores da parede do fundo.
GOLDEN_STYLES = {
    "ardosia": (("#2f3a4a", "#263040", "#3f4c5f", "#1a212d"), "flecks", ("#ffd75e", "#c98f2c"), ("#161c26", "#10151d", "#1f2733")),
    "obsidiana": (("#2b2433", "#211b28", "#3b3247", "#15111b"), "cracks", ("#e8a52e", "#8a5a1e"), ("#17121c", "#110d15", "#211a28")),
    "marmore": (("#cfc8bd", "#b8b0a4", "#e6e0d6", "#958c80"), "veins", ("#d9a02e", "#b88a3c"), ("#3a3531", "#302b28", "#46403b")),
    "arenito": (("#b5743a", "#99602f", "#cf8f4e", "#74451f"), "strata", ("#e8b45e", "#8a5228"), ("#3b2418", "#301c12", "#482d1e")),
    "vinho": (("#5e2b3a", "#4b2130", "#76394a", "#35161f"), "veins", ("#f0b83c", "#a8702a"), ("#2a131b", "#210e15", "#351a23")),
    "musgo": (("#24504c", "#1b403d", "#33655f", "#122c2a"), "flecks", ("#ffe08a", "#c98f2c"), ("#122624", "#0d1d1b", "#18312e")),
}
GOLDEN_STYLE = "ardosia"


def golden_rock(rng, style=None):
    colors, trim, (bright, dull), _ = GOLDEN_STYLES[style or GOLDEN_STYLE]
    img = ground(rng, *colors, 6)
    put = lambda x, y, c: img.putpixel((x % T, y % T), rgba(c))
    if trim == "flecks":  # pepitas soltas, bem poucas
        for _ in range(rng.randint(2, 4)):
            x, y = rng.randint(1, 13), rng.randint(1, 13)
            put(x, y, bright)
            put(x + rng.choice((0, 1)), y + 1, dull)
    elif trim == "strata":  # camadas horizontais
        for y in (3, 8, 12):
            x, end = rng.randint(0, 5), rng.randint(9, 15)
            for i in range(x, end):
                put(i, y + (i // 5) % 2, bright if rng.random() < 0.45 else dull)
    else:  # veios: finos e contínuos no "veins", partidos no "cracks"
        x, y = rng.randint(2, 13), 0
        while y < T:
            if trim == "veins" or rng.random() < 0.7:
                put(x, y, bright if rng.random() < 0.55 else dull)
            step = rng.choice((-1, 0, 1, 1))
            if step and rng.random() < 0.5:
                put(x + step, y, dull)
            x, y = x + step, y + 1
    return img


# Minério de ouro: pepitas arredondadas e brilhantes, sobre a pedra da região.
RAW_GOLD = ("#b06e16", "#f2b32c", "#fff0a0", ("#ffd75e", "#d8921e", "#fff6c8"))


def golden_ore(kind, colors):
    def make(rng, amount):
        img = golden_rock(rng)
        pieces = [shaded(mask, *colors[:3], False, colors[3], rng) for mask in rng.sample(PIECES[kind][min(amount, 3) - 1] * 2, amount)]
        img.alpha_composite(scatter(rng, pieces))
        return img
    return make


def vault_wall(rng):
    img = Image.new("RGBA", (T, T), rgba("#56656b"))
    draw = ImageDraw.Draw(img)
    draw.rectangle([0, 0, 15, 15], outline=rgba("#1f282b"))
    draw.line([(1, 1), (14, 1)], fill=rgba("#93a4a8"))
    draw.line([(1, 1), (1, 14)], fill=rgba("#74868b"))
    draw.rectangle([4, 4, 11, 11], outline=rgba("#3a474b"))
    draw.line([(5, 11), (11, 11)], fill=rgba("#74868b"))
    for x, y in ((2, 2), (13, 2), (2, 13), (13, 13)):
        img.putpixel((x, y), rgba("#e8b93c"))
    for _ in range(3):
        img.putpixel((rng.randint(5, 10), rng.randint(5, 10)), rgba("#4a585d"))
    return img


def old_planks(rng):
    img = Image.new("RGBA", (T, T), rgba("#6a4a34"))
    draw = ImageDraw.Draw(img)
    for y in (0, 8):
        draw.line([(0, y), (15, y)], fill=rgba("#93704c"))
        draw.line([(0, y + 7), (15, y + 7)], fill=rgba("#2c1d17"))
        for _ in range(4):
            x = rng.randint(1, 10)
            draw.line([(x, y + rng.randint(2, 5)), (x + rng.randint(2, 4), y + rng.randint(2, 5))], fill=rgba("#553926"))
    draw.rectangle([6, 0, 9, 15], fill=rgba("#56656b"))
    draw.line([(6, 0), (6, 15)], fill=rgba("#93a4a8"))
    for y in (3, 11):
        img.putpixel((8, y), rgba("#1f282b"))
    return img


KEY = "..###......|.#...#.....|.#...######|.#...#..#.#|..###...#.."


def key_stone(rng):
    img = stone(rng)
    layer = new(T, T)
    layer.alpha_composite(shaded(KEY, "#b8801e", "#f2c23c", "#fff0a0"), (2, 6))
    img.alpha_composite(outline(layer, "#2b2a3a"))
    return img


def metal_wall(rng):
    img = Image.new("RGBA", (T, T), rgba("#3d5256"))
    draw = ImageDraw.Draw(img)
    draw.rectangle([0, 0, 15, 15], outline=rgba("#263437"))
    draw.line([(1, 1), (14, 1)], fill=rgba("#5d797c"))
    draw.line([(1, 1), (1, 14)], fill=rgba("#4e686b"))
    draw.line([(1, 8), (14, 8)], fill=rgba("#2c3d40"))
    for x, y in ((3, 3), (12, 3), (3, 12), (12, 12)):
        img.putpixel((x, y), rgba("#8fb0b0"))
        img.putpixel((x, y + 1), rgba("#263437"))
    for _ in range(rng.randint(2, 6)):
        x, y = rng.randint(3, 12), rng.randint(9, 13)
        img.putpixel((x, y), rgba("#8a5a3c"))
    return img


GEAR = "..#..|.###.|##.##|.###.|..#.."
SCRAPS = ((GEAR, "#a87a1e", "#e8b93c", "#ffe9a0"), ("####|####|####|.##.", "#6f7a7c", "#a9b4b4", "#e2eded"), ("..##|.###|###.|##..", "#8f5a22", "#c98f2c", "#eec27a"),
          ("######|######", "#6f7a7c", "#a9b4b4", "#e2eded"), (GEAR, "#6b4a34", "#a8734a", "#d6a274"))

BIG_SCRAPS = (("..##.##..|.#######.|###...###|##.....##|.#.....#.|##.....##|###...###|.#######.|..##.##..", "#a87a1e", "#e8b93c", "#ffe9a0"),
              ("#######.|########|########|.######.|..####..", "#6f7a7c", "#a9b4b4", "#e2eded"),
              ("......###|....####.|..####...|####.....|##.......", "#8f5a22", "#c98f2c", "#eec27a"),
              ("###...###|#########|###...###", "#6b4a34", "#a8734a", "#d6a274"))


def scrap(rng, amount):
    img = ground(rng, "#5a4a3c", "#46392f", "#6d5b49", "#342a24", 6)
    pieces = [shaded(*choice) for choice in ([rng.choice(BIG_SCRAPS)] if amount == 1 else rng.sample(SCRAPS, amount))]
    img.alpha_composite(scatter(rng, pieces))
    return img


def dynamite(lit):
    def make(_rng):
        layer = new(T, T)
        draw = ImageDraw.Draw(layer)
        for x in (2, 6, 10):
            draw.rectangle([x, 6, x + 3, 14], fill=rgba("#ff7a5c" if lit else "#d8343a"))
            draw.line([(x, 6), (x, 14)], fill=rgba("#ffd0a0" if lit else "#f4696a"))
            draw.line([(x + 3, 6), (x + 3, 14)], fill=rgba("#9c1f33"))
        draw.rectangle([2, 9, 13, 11], fill=rgba("#3a2a2a"))
        draw.line([(2, 9), (13, 9)], fill=rgba("#6b5147"))
        draw.line([(8, 5), (8, 3), (10, 2), (12, 2)], fill=rgba("#d9c7a0"))
        if lit:
            draw.line([(12, 0), (12, 4)], fill=rgba("#fff3a0"))
            draw.line([(10, 2), (14, 2)], fill=rgba("#fff3a0"))
            layer.putpixel((12, 2), rgba("#ffffff"))
        return outline(layer)
    return make


BLOCKS = {
    "dirt": (dirt, 6), "stone": (stone, 6),
    "impulse_crystal": (crystal(True, "#1f9e62", "#4df08f", "#e4ffb8"), 1),
    "mining_crystal": (crystal(False, "#b02a6a", "#ff5f9e", "#ffd0e4"), 1),
    "metal_wall": (metal_wall, 4),
    "golden_rock": (golden_rock, 8), "vault_wall": (vault_wall, 4), "vault_door": (vault_wall, 1), "old_planks": (old_planks, 4), "key_stone": (key_stone, 1),
    "dynamite": (dynamite(False), 1), "dynamite_lit": (dynamite(True), 1),
}

# Escuro, meio, claro e pintas: azinhavre no cobre, ferrugem no ferro.
RAW_COPPER = ("#a3481f", "#dd7434", "#ffb273", ("#4d9c84", "#b9552a", "#f0935a"))
RAW_IRON = ("#7a5344", "#b98f79", "#e9cdb9", ("#9c4f2e", "#9d7462", "#cfa891"))
# Uma linha por quantidade que o bloco solta, na ordem dos .tres; oito desenhos em cada.
ORES = {
    "copper_ore": (ore("copper", *RAW_COPPER), (1, 2, 3)),
    "iron_ore": (ore("iron", *RAW_IRON), (1, 2, 3)),
    "coal_ore": (ore("coal", "#0d0c12", "#1f1d29", "#5a5870"), (1, 2, 3)),
    "quartz_ore": (ore("quartz", "#5aa6d8", "#a5ecff", "#ffffff"), (2, 3, 4)),
    "scrap_pile": (scrap, (1, 2, 3)),
    "gold_ore": (golden_ore("copper", RAW_GOLD), (1, 2, 3)),
    "golden_iron_ore": (golden_ore("iron", RAW_IRON), (1, 2, 3)),
}
ORE_VARIANTS = 8


def blocks():
    for name, (make, amounts) in ORES.items():
        rng = random.Random(name)
        sheet = new(T * ORE_VARIANTS, T * len(amounts))
        for row, amount in enumerate(amounts):
            sheet.paste(strip([make(rng, amount) for _ in range(ORE_VARIANTS)]), (0, row * T))
        save(sheet, f"blocks/{name}.png")
    for name, (make, variants) in BLOCKS.items():
        rng = random.Random(name)
        save(strip([make(rng) for _ in range(variants)]), f"blocks/{name}.png")
    # Grama: cobre o topo do bloco e sobe 3 px acima dele (quadro de 16x20, 4 px acima).
    rng = random.Random("grass")
    frames = []
    for _ in range(6):
        img = new(T, 20)
        for x in range(T):
            depth = rng.choice((3, 3, 4, 4, 5, 6))
            for y in range(depth):
                shade = "#8fd05a" if y == 0 else "#5fae46" if y < depth - 1 else "#3a7d3c"
                img.putpixel((x, 4 + y), rgba(shade))
            if rng.random() < 0.4:
                for y in range(rng.randint(1, 3)):
                    img.putpixel((x, 3 - y), rgba("#8fd05a" if y else "#5fae46"))
        if rng.random() < 0.5:
            x = rng.randint(3, 12)
            img.putpixel((x, 2), rgba("#5fae46"))
            img.putpixel((x, 3), rgba("#5fae46"))
            img.putpixel((x, 1), rgba(rng.choice(("#ffd75e", "#ff8fb4", "#f4f4ff"))))
        frames.append(img)
    save(strip(frames), "blocks/grass.png")
    # Rachaduras: cada estágio soma riscos ao anterior.
    marks = [[(8, 8), (6, 6), (6, 4), (4, 3)], [(8, 8), (10, 9), (11, 12), (13, 13)], [(8, 8), (10, 6), (12, 5), (14, 2)],
             [(8, 8), (6, 10), (3, 11), (2, 14)], [(6, 6), (3, 7), (1, 6)], [(10, 9), (13, 9), (15, 8)], [(6, 10), (7, 13), (6, 15)], [(10, 6), (9, 3), (10, 0)]]
    frames = []
    for count in (1, 3, 5, 8):
        img = new(T, T)
        draw = ImageDraw.Draw(img)
        for mark in marks[:count]:
            draw.line([(x, y + 1) for x, y in mark], fill=(255, 255, 255, 60))
        for mark in marks[:count]:
            draw.line(mark, fill=rgba("#120d18", 235))
        frames.append(img)
    save(strip(frames), "blocks/cracks.png")


# --- Minerador --------------------------------------------------------------

# Tronco e pernas são folhas separadas: dá para minerar andando.
BODY = """
....oooooo....
..ooyyyyyyoo..
.oyyYYyyyyylo.
.oyYYyyyyylLLo
oyyYyyyyyylLLo
odddddddddddoo
.oohhsssssso..
.ohhsssskskso.
.ohhsssskskSo.
.ohbbssssssno.
..obbbssbbbo..
..obBbbbbbbo..
.orrbBbbbbro..
.orRrbbbbrroo.
.orRrubburrro.
.orrruuuuurro.
..oeeeeGGeeo..
..ouuuuuuuUo..
..ovvuuuuuuo..
""".strip().split("\n")
COLORS = {"o": OUTLINE, "y": "#f2b632", "Y": "#ffe07a", "d": "#b9791c", "l": "#cfd6e6", "L": "#fffbd0", "h": "#6e4023", "s": "#f0b98d",
          "S": "#d99a70", "n": "#e09a78", "k": "#2a1c2c", "b": "#8a4f2a", "B": "#a86a3c", "r": "#3a9583", "R": "#2b7468", "u": "#565a86",
          "U": "#6d72a3", "v": "#454870", "e": "#5a3a28", "G": "#f2c14e"}
F = 32
FEET = 27
HIP = 20
SHOULDER = (16, 17)


def leg(foot, lift, far):
    """Perna curta, do quadril ao pé; a de trás é mais escura."""
    layer = new(F, F)
    draw = ImageDraw.Draw(layer)
    hip = 13 if far else 16
    cloth, side, boot, sole = ("#393c60", "#30324f", "#53301f", "#33201a") if far else ("#565a86", "#454870", "#744629", "#402618")
    bottom = FEET - lift
    for y in range(HIP, bottom - 2):
        x = hip + round(foot * (y - HIP + 1) / (FEET - 2 - HIP))
        draw.line([(x, y), (x + 2, y)], fill=rgba(cloth))
        draw.point((x, y), fill=rgba(side))
    x = hip + foot
    draw.rectangle([x, bottom - 3, x + 2, bottom - 1], fill=rgba(boot))
    draw.point((x + 3, bottom - 2), fill=rgba(boot))
    draw.line([(x, bottom - 1), (x + 3, bottom - 1)], fill=rgba(sole))
    return outline(layer)


def legs(back=(0, 0), front=(0, 0)):
    img = leg(*back, True)
    img.alpha_composite(leg(*front, False))
    return img


def arm(hand, bob, far=False):
    layer = new(F, F)
    draw = ImageDraw.Draw(layer)
    draw.line([(SHOULDER[0] + (2 if far else -2), SHOULDER[1] + bob), hand], fill=rgba("#2b7468" if far else "#4fb39e"), width=2)
    draw.rectangle([hand[0], hand[1], hand[0] + 1, hand[1] + 1], fill=rgba("#c98f68" if far else "#f0b98d"))
    return outline(layer)


def torso(bob=0, hand=(13, 21), other=None):
    img = arm(other, bob, True) if other else new(F, F)
    body = new(F, F)
    for y, row in enumerate(BODY):
        for x, key in enumerate(row):
            if key != ".":
                body.putpixel((9 + x, 4 + y + bob), rgba(COLORS[key]))
    img.alpha_composite(body)
    img.alpha_composite(arm(hand, bob))
    return img


# Golpe em seis tempos: ergue, segura, desce, acerta e volta. Ângulo da picareta em graus.
SWING = (-128, -118, -70, -8, 28, -50)
METALS = [("#a5713e", "#d6a46a"), ("#d9762c", "#ffc07a"), ("#cfd8e6", "#ffffff"), ("#5f83b5", "#c4e2ff")]  # madeira, cobre, ferro, aço
HANDLES = ["#7a4a2a", "#9a6236", "#9a6236", "#6a3a4a"]


def swing(angle):
    """Mão e ponta da picareta neste momento do golpe."""
    a, b = math.radians(max(angle, -100)), math.radians(angle)
    hand = (SHOULDER[0] + math.cos(a) * 5, SHOULDER[1] - 1 + math.sin(a) * 5)
    return tuple(map(round, hand)), (round(hand[0] + math.cos(b) * 8), round(hand[1] + math.sin(b) * 8))


def pickaxe_frame(hand, tip, handle, metal, shine):
    layer = new(F, F)
    draw = ImageDraw.Draw(layer)
    draw.line([hand, tip], fill=rgba(handle), width=2)
    angle = math.atan2(tip[1] - hand[1], tip[0] - hand[0])
    points = []
    for i in range(-5, 6):
        along = -abs(i) ** 1.5 / 4.0
        points.append((tip[0] + math.cos(angle) * along - math.sin(angle) * i, tip[1] + math.sin(angle) * along + math.cos(angle) * i))
    draw.line(points, fill=rgba(metal), width=2)
    draw.line(points[:6], fill=rgba(shine), width=1)
    return outline(layer)


def player():
    cycle = [i / 8 * math.tau for i in range(8)]
    stride = lambda p: (round(2 * math.cos(p)), round(max(0.0, -math.sin(p)) * 2))
    leg_frames = [legs()] + [legs(stride(p + math.pi), stride(p)) for p in cycle]
    leg_frames += [legs((-1, 2), (1, 3)), legs((-2, 1), (1, 0))]  # subindo, caindo
    save(strip(leg_frames), "player/legs.png")
    down = [abs(math.cos(p)) > 0.8 for p in cycle]
    frames = [torso(0), torso(0, (13, 21)), torso(1, (13, 22)), torso(1, (13, 22))]
    frames += [torso(int(low), (13 - round(3 * math.cos(p)), 21 - round(abs(math.cos(p)))), (17 + round(3 * math.cos(p)), 21)) for p, low in zip(cycle, down)]
    frames += [torso(0, (11, 14), (21, 13)), torso(0, (10, 16), (22, 16))]
    frames += [torso(int(angle > -20), swing(angle)[0]) for angle in SWING]
    save(strip(frames), "player/miner.png")
    sheet = new(F * len(SWING), F * len(METALS))
    for level, (metal, shine) in enumerate(METALS):
        for i, angle in enumerate(SWING):
            sheet.paste(pickaxe_frame(*swing(angle), HANDLES[level], metal, shine), (i * F, level * F))
    save(sheet, "player/pickaxe.png")


# --- Mundo ------------------------------------------------------------------

def wall(name, base, dark, light, extra=None):
    rng = random.Random(name)
    size = 64
    img = Image.new("RGBA", (size, size), rgba(base))
    for color, count in ((dark, 60), (light, 26)):
        for _ in range(count):
            x, y, w, h = rng.randrange(size), rng.randrange(size), rng.randint(2, 6), rng.randint(1, 3)
            for dy in range(h):
                for dx in range(w - dy):
                    img.putpixel(((x + dx) % size, (y + dy) % size), rgba(color))
    if extra:
        extra(img, rng)
    save(img, f"world/{name}.png")


def crystals_back(img, rng):
    draw = ImageDraw.Draw(img)
    for _ in range(7):
        x, y, h = rng.randint(6, 56), rng.randint(16, 60), rng.randint(6, 13)
        draw.polygon([(x, y - h), (x + 3, y - h // 2), (x + 2, y), (x - 2, y), (x - 3, y - h // 2)], fill=rgba("#4b3f8c"))
        draw.line([(x, y - h), (x - 3, y - h // 2), (x - 2, y)], fill=rgba("#7a6fd0"))


def ruins_back(img, _rng):
    draw = ImageDraw.Draw(img)
    for y in (0, 32):
        draw.line([(0, y), (63, y)], fill=rgba("#17211f"))
        draw.line([(0, y + 1), (63, y + 1)], fill=rgba("#354744"))
        offset = 0 if y == 0 else 16
        for x in (offset, offset + 32):
            draw.line([(x, y), (x, y + 31)], fill=rgba("#17211f"))
            for dy in (4, 27):
                img.putpixel(((x + 3) % 64, y + dy), rgba("#4f6a66"))
    draw.rectangle([0, 19, 63, 22], fill=rgba("#2c3b39"))
    draw.line([(0, 19), (63, 19)], fill=rgba("#476059"))
    draw.rectangle([44, 17, 48, 24], fill=rgba("#3c504c"))


BAYER = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]


def sky():
    """Entardecer: faixas com pontilhado. A base da imagem fica na superfície."""
    colors = [rgba(c) for c in ("#141233", "#1f1a4a", "#352463", "#573078", "#873f80", "#c25a78", "#f0876a", "#ffc07a")]
    h = 640
    img = new(4, h)
    for y in range(h):
        # Metade de baixo concentra as cores quentes do horizonte.
        t = (y / (h - 1)) ** 2.2 * (len(colors) - 1)
        for x in range(4):
            level = int(t + (BAYER[y % 4][x] + 0.5) / 16.0)
            img.putpixel((x, y), colors[min(level, len(colors) - 1)])
    save(img, "world/sky.png")
    rng = random.Random("stars")
    img = new(256, 256)
    for _ in range(70):
        x, y = rng.randrange(1, 255), rng.randrange(1, 255)
        img.putpixel((x, y), rgba("#ffffff", rng.choice((90, 140, 220))))
        if rng.random() < 0.12:
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                img.putpixel((x + dx, y + dy), rgba("#cfd0ff", 90))
    save(img, "world/stars.png")
    rng = random.Random("clouds")
    img = new(512, 96)
    draw = ImageDraw.Draw(img)
    for cx, cy, size in ((60, 30, 26), (190, 64, 34), (320, 22, 20), (430, 56, 30)):
        puffs = [(cx + rng.randint(-size, size), cy + rng.randint(-3, 3), rng.randint(5, 10)) for _ in range(7)]
        for shade, dy in (("#b3567f", 3), ("#e98b86", 0), ("#ffc3a0", -2)):
            for x, y, r in puffs:
                r2 = r if dy >= 0 else r - 3
                draw.ellipse([x - r2 * 1.8, y + dy - r2 * 0.6, x + r2 * 1.8, y + dy + r2 * 0.6], fill=rgba(shade))
    save(img, "world/clouds.png")
    # Serras distantes: soma de senos com período igual à largura, para repetir sem emenda.
    for name, color, edge, height, waves in (("hills_far", "#6b3a78", "#8a4a86", 78, (2, 5, 11)), ("hills_near", "#3d2759", "#56356f", 48, (3, 7, 13))):
        img = new(512, 96)
        for x in range(512):
            a = x / 512 * math.tau
            top = height * (0.62 + 0.2 * math.sin(a * waves[0]) + 0.12 * math.sin(a * waves[1] + 1) + 0.06 * math.sin(a * waves[2] + 2))
            for y in range(96 - round(top), 96):
                img.putpixel((x, y), rgba(edge if y < 98 - round(top) else color))
        save(img, f"world/{name}.png")


def base():
    """Oficina do minerador, 112x64, com o chão na última linha."""
    img = new(112, 64)
    d = ImageDraw.Draw(img)
    d.rectangle([22, 24, 89, 63], fill=rgba("#7a4c32"))
    for y in range(28, 64, 5):
        d.line([(22, y), (89, y)], fill=rgba("#5d3826"))
    for x in (22, 54, 86):
        d.rectangle([x, 24, x + 3, 63], fill=rgba("#a06a42"))
        d.line([(x, 24), (x, 63)], fill=rgba("#c08a58"))
    for i in range(18):  # telhado
        d.line([(16 + i, 25 - i), (95 - i, 25 - i)], fill=rgba("#a8433f" if i % 4 else "#7c2d38"))
    d.line([(16, 26), (95, 26)], fill=rgba("#5a2030"))
    d.rectangle([72, 2, 78, 14], fill=rgba("#6d7183"))
    d.rectangle([71, 1, 79, 3], fill=rgba("#484a5b"))
    d.rectangle([31, 34, 47, 46], fill=rgba("#5d3826"))  # janela acesa
    d.rectangle([32, 35, 46, 45], fill=rgba("#ffd97a"))
    d.line([(39, 35), (39, 45)], fill=rgba("#a06a42"))
    d.line([(32, 40), (46, 40)], fill=rgba("#a06a42"))
    d.rectangle([62, 38, 79, 63], fill=rgba("#3a2430"))  # porta
    d.rectangle([64, 40, 77, 63], fill=rgba("#8d5a38"))
    d.line([(70, 40), (70, 63)], fill=rgba("#6b4029"))
    d.rectangle([74, 51, 75, 53], fill=rgba("#ffd75e"))
    d.rectangle([49, 14, 63, 21], fill=rgba("#f2d9a0"))  # placa com picareta
    d.line([(53, 20), (59, 16)], fill=rgba("#7a4c32"))
    d.line([(56, 15), (60, 15), (61, 19)], fill=rgba("#484a5b"))
    d.rectangle([4, 52, 15, 63], fill=rgba("#9a6236"))  # caixote
    d.rectangle([4, 52, 15, 63], outline=rgba("#c08a58"))
    d.line([(5, 62), (14, 53)], fill=rgba("#c08a58"))
    d.line([(101, 34), (101, 63)], fill=rgba("#6b4029"), width=2)  # poste com lampião
    d.line([(96, 34), (102, 34)], fill=rgba("#6b4029"))
    d.rectangle([94, 36, 98, 42], fill=rgba("#fff0a8"))
    d.rectangle([94, 35, 98, 35], fill=rgba("#484a5b"))
    save(outline(img), "world/base.png")
    img = new(32, 6)
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, 31, 5], fill=rgba("#b9824e"))
    d.line([(0, 0), (31, 0)], fill=rgba("#e6b67c"))
    d.line([(0, 5), (31, 5)], fill=rgba("#5d3826"))
    for x in (0, 16):
        d.line([(x, 1), (x, 5)], fill=rgba("#7a4c32"))
        img.putpixel((x + 3, 2), rgba("#5d3826"))
        img.putpixel((x + 12, 2), rgba("#5d3826"))
    save(img, "world/platform.png")


def world():
    wall("wall_mine", "#33232a", "#291b23", "#402d33")
    wall("wall_crystal", "#2a2354", "#211b45", "#352c68", crystals_back)
    wall("wall_complex", "#22302f", "#1c2827", "#2a3a38", ruins_back)
    wall("wall_golden", *GOLDEN_STYLES[GOLDEN_STYLE][3])
    sky()
    base()


# --- Estruturas -------------------------------------------------------------

def framed(d, box, fill):
    """Retângulo com contorno por dentro."""
    x0, y0, x1, y1 = box
    d.rectangle([x0, y0, x1, y1], fill=rgba(OUTLINE))
    d.rectangle([x0 + 1, y0 + 1, x1 - 1, y1 - 1], fill=rgba(fill))


def camp():
    """Barraca, tronco com a picareta, tripé da panela: 192x64, com o chão na última linha. Fogo e baú são à parte."""
    img, f = new(192, 64), 64
    d = ImageDraw.Draw(img)
    d.polygon([(112, f), (146, f - 45), (182, f)], fill=rgba(OUTLINE))  # barraca
    d.polygon([(115, f - 1), (146, f - 42), (160, f - 1)], fill=rgba("#b98a54"))
    d.polygon([(147, f - 42), (179, f - 1), (161, f - 1)], fill=rgba("#8a6238"))
    d.polygon([(128, f - 1), (144, f - 29), (151, f - 1)], fill=rgba("#2a1a1c"))
    d.line([(116, f - 2), (145, f - 41)], fill=rgba("#e0b67c"))
    for x, y in ((134, f - 18), (156, f - 14)):
        d.rectangle([x, y, x + 5, y + 5], fill=rgba("#9b4f43"))
    d.line([(146, f - 46), (146, f - 42)], fill=rgba("#5d3820"))
    d.line([(182, f - 1), (189, f - 1)], fill=rgba("#c9b48a"))
    d.rectangle([132, f - 4, 148, f - 1], fill=rgba("#4d7a6a"))
    d.rectangle([132, f - 4, 136, f - 1], fill=rgba("#d8d0c0"))
    d.rounded_rectangle([7, f - 10, 31, f - 1], 3, fill=rgba(OUTLINE))  # tronco
    d.rounded_rectangle([8, f - 9, 30, f - 2], 3, fill=rgba("#6e4327"))
    d.line([(10, f - 8), (27, f - 8)], fill=rgba("#99643c"))
    d.ellipse([23, f - 9, 30, f - 2], fill=rgba("#b98a5a"))
    d.ellipse([25, f - 7, 28, f - 4], fill=rgba("#6e4327"))
    img.alpha_composite(Image.open(ROOT / "sprites/icons/pickaxe_2.png"), (8, f - 23))
    d.line([(42, f - 31), (66, f - 31)], fill=rgba("#8d98a3"))
    for x in (42, 66):
        d.line([(x, f - 31), (x, f - 1)], fill=rgba("#5d3820"))
    framed(d, (49, f - 32, 59, f - 27), "#484a5b")
    save(img, "structures/camp.png")


def fire():
    frames = []
    for i in range(4):
        img = new(32, 40)
        d = ImageDraw.Draw(img)
        x, y = 16, 40
        for a, b in ((-9, 7), (-7, 9)):
            d.line([(x + a, y - 2), (x + b, y - 4)], fill=rgba(OUTLINE), width=5)
        d.line([(x - 8, y - 2), (x + 7, y - 4)], fill=rgba("#7a4a2a"), width=3)
        d.line([(x - 7, y - 4), (x + 8, y - 2)], fill=rgba("#9a6236"), width=3)
        for u in (-12, -8, 9, 12):
            framed(d, (x + u - 2, y - 4, x + u + 1, y - 1), "#8b8fa0")
        lean, tall = (0, 1, 0, -1)[i], (0, 2, -1, 1)[i]
        for w, h, color in ((7, 19, "#e4572e"), (5, 13, "#ffb13d"), (2, 7, "#fff1b0")):
            h += tall
            d.polygon([(x - w, y - 6), (x - w - 1, y - 10), (x - w // 2, y - 7 - h // 2), (x - 1 + lean * 2, y - 6 - h),
                       (x + w // 2 + 1, y - 8 - h // 2), (x + w, y - 11), (x + w, y - 6)], fill=rgba(color))
        for a, b in ((-6, 26), (5, 29), (1, 33), (8, 21)):
            img.putpixel((x + a, max(y - b - i * 2, 0)), rgba("#ffb13d"))
        frames.append(img)
    save(strip(frames), "structures/fire.png")


def chest(d, x, y, body, lid, band, is_open=False):
    """Baú de 21x15 com a base em y."""
    if is_open:
        framed(d, (x, y - 15, x + 20, y - 9), lid)
        framed(d, (x, y - 10, x + 20, y - 1), "#1c1216")
        d.rectangle([x + 1, y - 7, x + 19, y - 2], fill=rgba(body))
    else:
        framed(d, (x, y - 14, x + 20, y - 1), lid)
        d.rectangle([x + 1, y - 8, x + 19, y - 8], fill=rgba(OUTLINE))
        d.rectangle([x + 1, y - 7, x + 19, y - 2], fill=rgba(body))
    for u in (3, 16):
        d.rectangle([x + u, y - 7 if is_open else y - 13, x + u + 1, y - 2], fill=rgba(band))
    if not is_open:
        framed(d, (x + 8, y - 10, x + 12, y - 5), "#ffd75e")


def ingot(d, x, y, colors):
    """Lingote de 11x5 com a base em y; cores: claro, meio, escuro."""
    d.rectangle([x, y - 5, x + 10, y - 1], fill=rgba(OUTLINE))
    d.rectangle([x + 2, y - 4, x + 8, y - 4], fill=rgba(colors[0]))
    d.rectangle([x + 1, y - 3, x + 9, y - 3], fill=rgba(colors[1]))
    d.rectangle([x + 1, y - 2, x + 9, y - 2], fill=rgba(colors[2]))


INGOTS = {"copper_ingot": ("#ffc99a", "#dd7434", "#a3481f"), "iron_ingot": ("#f4e2d4", "#b98f79", "#7a5344"),
          "steel": ("#e6f4ff", "#7fa3cf", "#4a6a94"), "gold_ingot": ("#fff0a8", "#f0b72e", "#a8691c")}


def wheel(d, x, y, r, shut):
    d.ellipse([x - r, y - r, x + r, y + r], fill=rgba(OUTLINE))
    d.ellipse([x - r + 2, y - r + 2, x + r - 2, y + r - 2], fill=rgba("#56656b"))
    d.arc([x - r + 2, y - r + 2, x + r - 2, y + r - 2], 180, 300, fill=rgba("#a9b4b4"))
    reach = r - 4
    for angle in range(0 if shut else 22, 180, 45):
        u, v = math.cos(math.radians(angle)) * reach, math.sin(math.radians(angle)) * reach
        d.line([(x - u, y - v), (x + u, y + v)], fill=rgba("#e8b93c"))
    d.rectangle([x - 1, y - 1, x + 1, y + 1], fill=rgba("#ffe9a0"))


def vault():
    """Interior de 128x64 em dois quadros: cheio e vazio. A porta fica do lado esquerdo."""
    frames = []
    for empty in (False, True):
        img, f = new(128, 64), 64
        for y in range(0, 64, 16):
            for x in range(0, 128, 16):
                img.paste(Image.new("RGBA", (16, 16), rgba("#263235")), (x, y))
        d = ImageDraw.Draw(img)
        for x in range(0, 128, 16):
            d.line([(x, 0), (x, 63)], fill=rgba("#1b2528"))
            d.line([(x + 1, 0), (x + 1, 63)], fill=rgba("#33433f"))
        d.line([(0, 63), (127, 63)], fill=rgba("#56656b"))
        d.rectangle([42, 24, 118, 26], fill=rgba(OUTLINE))
        d.line([(43, 25), (117, 25)], fill=rgba("#93a4a8"))
        if not empty:
            for x in (50, 62, 92):
                ingot(d, x, 24, INGOTS["gold_ingot"])
            for x in (78, 104):
                ingot(d, x, 24, INGOTS["steel"])
            for x, y in ((84, f), (95, f), (106, f), (90, f - 5), (101, f - 5), (95, f - 10)):
                ingot(d, x, y, INGOTS["gold_ingot"])
        chest(d, 52, f, "#3f4e55", "#56656b", "#e8b93c", empty)
        frames.append(img)
    save(strip(frames), "structures/vault.png")
    img = new(16, 32)
    d = ImageDraw.Draw(img)
    framed(d, (0, 0, 15, 31), "#3a474b")
    for y in (3, 28):
        d.point([(3, y), (12, y)], fill=rgba("#e8b93c"))
    wheel(d, 8, 13, 7, True)
    framed(d, (5, 22, 10, 28), "#e8b93c")  # fechadura
    d.line([(7, 24), (7, 26)], fill=rgba(OUTLINE), width=2)
    save(img, "structures/vault_door.png")
    img = new(32, 32)
    wheel(ImageDraw.Draw(img), 14, 17, 13, False)
    save(img, "structures/vault_open.png")


def cage(d, x, floor, top, broken=False):
    """Gaiola de mina 40x46 entre dois trilhos, com o cabo até `top`."""
    wood, wood_l, gold, gold_l, iron, iron_l = (("#5f4330", "#7a5a42", "#7d6a3a", "#94814e", "#4b5257", "#6c757b") if broken
                                                else ("#8a5430", "#c08350", "#d99a2b", "#ffe08a", "#56656b", "#a9b8bf"))
    for u in (-29, 24):
        framed(d, (x + u, top, x + u + 5, floor - 1), wood)
        d.line([(x + u + 1, top + 1, ), (x + u + 1, floor - 2)], fill=rgba(wood_l))
        for y in range(top + 8, floor - 6, 18):
            framed(d, (x + u, y, x + u + 5, y + 3), iron_l)
    t = floor - 46
    d.line([(x, top), (x, top + 14 if broken else t - 9)], fill=rgba("#c7ced6"))
    d.line([(x + 1, top), (x + 1, top + 10 if broken else t - 9)], fill=rgba("#6c757b"))
    if broken:
        d.line([(x, top + 14), (x + 4, top + 19)], fill=rgba("#c7ced6"))
    d.polygon([(x - 22, t + 3), (x - 14, t - 6), (x + 14, t - 6), (x + 22, t + 3)], fill=rgba(OUTLINE))
    d.polygon([(x - 19, t + 2), (x - 13, t - 5), (x + 13, t - 5), (x + 19, t + 2)], fill=rgba(gold))
    d.line([(x - 13, t - 5), (x + 13, t - 5)], fill=rgba(gold_l))
    framed(d, (x - 3, t - 10, x + 3, t - 5), iron_l)
    d.rectangle([x - 21, t + 3, x + 21, floor - 1], fill=rgba(OUTLINE))
    d.rectangle([x - 19, t + 5, x + 19, floor - 6], fill=rgba("#2a1c1a" if broken else "#3a2620"))
    for u in range(-16, 18, 8):
        d.line([(x + u, t + 5), (x + u, floor - 7)], fill=rgba("#1f1514" if broken else "#51362b"))
    d.rectangle([x - 20, floor - 6, x + 20, floor - 2], fill=rgba(iron))
    d.line([(x - 20, floor - 6), (x + 20, floor - 6)], fill=rgba(iron_l))
    for u in (-20, 17):
        d.rectangle([x + u, t + 4, x + u + 3, floor - 6], fill=rgba(gold))
        d.line([(x + u, t + 4), (x + u, floor - 6)], fill=rgba(gold_l))
    for u in (-15, -12, -9):  # grade sanfonada recolhida
        d.line([(x + u, t + 6), (x + u, floor - 7)], fill=rgba(iron_l))
    for y in range(t + 8, floor - 12, 8):
        d.line([(x - 15, y), (x - 9, y + 6)], fill=rgba(iron))
        d.line([(x - 9, y), (x - 15, y + 6)], fill=rgba(iron))
    if broken:
        for a, b in (((x - 6, t + 12), (x + 17, t + 17)), ((x - 4, floor - 15), (x + 18, floor - 21))):
            d.line([a, b], fill=rgba(OUTLINE), width=6)
            d.line([a, b], fill=rgba("#8a6a4a"), width=4)
        framed(d, (x + 32, floor - 7, x + 42, floor - 1), "#6c757b")
        d.ellipse([x + 45, floor - 9, x + 53, floor - 1], fill=rgba(OUTLINE))
        d.ellipse([x + 46, floor - 8, x + 52, floor - 2], fill=rgba("#94814e"))
        d.point([(x + 49, floor - 5)], fill=rgba(OUTLINE))
    else:
        framed(d, (x - 2, t + 4, x + 4, t + 11), "#fff3b8")
        framed(d, (x + 31, floor - 24, x + 37, floor - 1), iron)
        d.line([(x + 34, floor - 20), (x + 39, floor - 29)], fill=rgba("#a9b8bf"))
        d.ellipse([x + 37, floor - 32, x + 41, floor - 28], fill=rgba("#e5484d"))


def elevator():
    """Sala de 256x80 com o poço de 64 px acima, em dois quadros (quebrado e consertado); e a torre da base."""
    frames = []
    for broken in (True, False):
        img = new(256, 144)
        d = ImageDraw.Draw(img)
        for x0, x1 in ((0, 95), (160, 255)):  # vigas do teto e escoras
            framed(d, (x0, 64, x1, 70), "#5f4330" if broken else "#7a4a2a")
            d.line([(x0 + 1, 65), (x1 - 1, 65)], fill=rgba("#7a5a42" if broken else "#a56c3e"))
        for x in (0, 250):
            framed(d, (x, 71, x + 5, 143), "#5f4330" if broken else "#7a4a2a")
        for x in (39, 211):  # lampiões, apagados até o conserto
            d.line([(x + 3, 71), (x + 3, 80)], fill=rgba("#4a3524"))
            framed(d, (x, 80, x + 6, 88), "#3a3f4a" if broken else "#ffc94d")
            if not broken:
                d.rectangle([x + 2, 83, x + 4, 85], fill=rgba("#fff3b8"))
        cage(d, 128, 144, 0, broken)
        frames.append(img)
    save(strip(frames), "structures/elevator_bottom.png")
    f, c = 112, 48
    for broken in (False, True):
        img = new(96, 112)
        d = ImageDraw.Draw(img)
        wood, wood_l, beam = ("#5f4330", "#7a5a42", "#6b4c36") if broken else ("#8a5430", "#c08350", "#a56c3e")
        for a, b in ((c - 34, c - 6), (c + 34, c + 6)):
            d.line([(a, f - 1), (b, f - 92)], fill=rgba(OUTLINE), width=7)
            d.line([(a, f - 1), (b, f - 92)], fill=rgba(wood), width=5)
            d.line([(a - 1, f - 1), (b - 1, f - 92)], fill=rgba(wood_l))
        for y, u in ((f - 66, 16), (f - 84, 10)):
            if broken and u == 16:  # viga solta de um lado
                d.line([(c - u, y + 1), (c + u, y + 9)], fill=rgba(OUTLINE), width=6)
                d.line([(c - u + 1, y + 1), (c + u - 1, y + 9)], fill=rgba(beam), width=4)
            else:
                framed(d, (c - u, y, c + u, y + 4), beam)
        cage(d, c, f, f - 76, broken)
        gold, gold_l = ("#7d6a3a", "#94814e") if broken else ("#d99a2b", "#ffe08a")
        d.ellipse([c - 12, f - 108, c + 12, f - 84], fill=rgba(OUTLINE))
        d.ellipse([c - 10, f - 106, c + 10, f - 86], fill=rgba(gold))
        d.ellipse([c - 7, f - 103, c + 7, f - 89], fill=rgba("#6a3a55"))
        for angle in range(0, 180, 45):
            u, v = math.cos(math.radians(angle)) * 9, math.sin(math.radians(angle)) * 9
            d.line([(c - u, f - 96 - v), (c + (0 if broken and angle == 45 else u), f - 96 + (0 if broken and angle == 45 else v))], fill=rgba(gold_l))
        d.rectangle([c - 2, f - 98, c + 2, f - 94], fill=rgba(OUTLINE))
        if broken:
            d.polygon([(c, f - 96), (c + 5, f - 110), (c + 14, f - 110), (c + 14, f - 100)], fill=(0, 0, 0, 0))  # pedaço que falta na roda
            d.rectangle([c + 43, f - 12, c + 47, f - 1], fill=(0, 0, 0, 0))
            framed(d, (c - 28, f - 36, c + 28, f - 22), "#e2b04a")  # placa
            d.line([(c - 27, f - 35), (c + 27, f - 35)], fill=rgba("#ffd98a"))
            for x in (c - 26, c + 26):
                d.point([(x, f - 33), (x, f - 25)], fill=rgba("#7a4a2a"))
            write(img, "QUEBRADO", c - 23, f - 32, "#5a1f1a")
        save(img, "structures/elevator_top_broken.png" if broken else "structures/elevator_top.png")


def write(img, text, x, y, color):
    """Texto em maiúsculas com a letra do jogo."""
    rows = {part[0]: part[2:] for part in GLYPHS.strip().replace("\n", "|").split("|")}
    for char in text:
        for i in range(len(rows[char]) // 2):
            for u in range(5):
                if int(rows[char][i * 2:i * 2 + 2], 16) >> (4 - u) & 1:
                    img.putpixel((x + u, y + i), rgba(color))
        x += 6


def forges():
    """Forja de pedra com chaminé, 32x52 com o chão na última linha: um quadro apagada e quatro acesa."""
    frames = []
    for i in range(5):
        img = new(32, 52)
        d = ImageDraw.Draw(img)
        lit = i > 0
        d.rectangle([18, 12, 24, 28], fill=rgba("#6d7183"))  # chaminé
        d.line([(18, 12), (18, 28)], fill=rgba("#a9b0c0"))
        d.rectangle([17, 10, 25, 12], fill=rgba("#484a5b"))
        d.polygon([(3, 50), (3, 30), (7, 25), (24, 25), (28, 30), (28, 50)], fill=rgba("#6d7183"))  # corpo
        d.line([(7, 25), (24, 25)], fill=rgba("#a9b0c0"))
        d.line([(3, 30), (6, 26)], fill=rgba("#a9b0c0"))
        d.line([(27, 30), (27, 50)], fill=rgba("#535667"))
        for x, y, w in ((4, 31, 5), (20, 28, 6), (10, 27, 5), (23, 34, 4), (4, 37, 3), (24, 41, 3), (4, 43, 3)):  # pedras
            d.rectangle([x, y, x + w - 1, y + 2], fill=rgba("#868b9e"))
            d.line([(x, y + 3), (x + w - 1, y + 3)], fill=rgba("#484a5b"))
        d.rectangle([2, 48, 29, 50], fill=rgba("#484a5b"))  # soleira
        d.line([(2, 48), (29, 48)], fill=rgba("#868b9e"))
        d.polygon([(8, 47), (8, 37), (11, 33), (20, 33), (23, 37), (23, 47)], fill=rgba(OUTLINE))  # boca
        d.polygon([(9, 47), (9, 38), (12, 34), (19, 34), (22, 38), (22, 47)], fill=rgba("#7c2d1c" if lit else "#2a1a1c"))
        d.line([(9, 47), (22, 47)], fill=rgba("#e4572e" if lit else "#3a2a2a"))
        for x in (10, 13, 17, 20):  # brasas
            d.rectangle([x, 46, x + 1, 46], fill=rgba("#ffb13d" if lit else "#4a3a3c"))
        if lit:
            lean, tall = (0, 1, 0, -1)[i - 1], (0, 1, -1, 1)[i - 1]
            for w, h, color in ((5, 9, "#e4572e"), (3, 6, "#ffb13d"), (1, 3, "#fff1b0")):
                d.polygon([(15 - w, 46), (15 - w, 43), (15 + lean, 46 - h - tall), (16 + w, 42), (16 + w, 46)], fill=rgba(color))
            for x, y in ((7, 36), (24, 36), (12, 31), (19, 31)):  # a pedra em volta pega a luz
                img.putpixel((x, y), rgba("#ffb13d"))
        img = outline(img)
        if lit:  # fumaça, sem contorno
            d = ImageDraw.Draw(img)
            for n in range(3):
                rise = (i - 1 + n * 4) % 12
                x, y, r = 21 + (0, 1, 2, 1)[(rise // 2) % 4], 8 - rise * 2 // 3, 1 + rise // 5
                d.ellipse([x - r, max(y - r, 0), x + r, y + r], fill=rgba("#b9b2c4", 190 - rise * 12))
        frames.append(img)
    save(strip(frames), "structures/forge.png")


def structures():
    forges()
    camp()
    fire()
    sheet = new(48, 16)
    for i in range(2):
        chest(ImageDraw.Draw(sheet), i * 24 + 2, 16, "#8a5a34", "#a56c3e", "#6f7a7c", i == 1)
    save(sheet, "structures/chest.png")
    vault()
    elevator()


def explosion():
    """6 quadros de 96x96; o raio máximo bate com os 2,5 blocos quebrados."""
    rng = random.Random("boom")
    blobs = [(i * 2.4 + rng.uniform(-0.2, 0.2), math.sqrt((i + 0.5) / 34), rng.uniform(8, 13)) for i in range(34)]
    frames = []
    for i in range(6):
        img = new(96, 96)
        d = ImageDraw.Draw(img)
        reach = (0.35, 0.75, 1.0, 1.0, 1.0, 1.0)[i] * 30
        shrink = (1.0, 1.0, 0.9, 0.7, 0.45, 0.25)[i]
        layers = (("#5b3444", 1.0), ("#e5552f", 0.85), ("#ffb03a", 0.6), ("#fff6c8", 0.3))
        for n, (color, scale) in enumerate(layers[:4 if i < 3 else 5 - i if i < 5 else 1]):
            for angle, distance, size in blobs:
                r = size * shrink * scale
                x, y = 48 + math.cos(angle) * reach * distance, 48 + math.sin(angle) * reach * distance
                d.ellipse([x - r, y - r, x + r, y + r], fill=rgba(color))
        frames.append(img)
    save(strip(frames), "effects/explosion.png")


# --- Ícones -----------------------------------------------------------------

def icon(name, *shapes):
    img = new(T, T)
    d = ImageDraw.Draw(img)
    for kind, points, color, *width in shapes:
        fill = rgba(color)
        if kind == "p":
            d.polygon(points, fill=fill)
        elif kind == "l":
            d.line(points, fill=fill, width=width[0] if width else 1)
        elif kind == "r":
            d.rectangle(points, fill=fill)
        elif kind == "e":
            d.ellipse(points, fill=fill)
    save(outline(img), f"icons/{name}.png")


def nugget(name, dark, mid, light):
    icon(name, ("p", [(2, 9), (5, 4), (10, 3), (13, 7), (12, 12), (5, 13)], mid), ("p", [(5, 13), (8, 9), (13, 8), (12, 12)], dark),
         ("l", [(3, 8), (5, 5), (9, 4)], light), ("r", [6, 7, 7, 7], light))


def icons():
    for name, colors, mask in (("copper", RAW_COPPER, "....###.....|..######....|.########...|.#########..|###########.|############|.###########|.##########.|..####.###..|...##......."),
                               ("iron", RAW_IRON, ".....####...|...#######..|.##########.|############|############|############|.###########|.##########.|..########..|....####....")):
        *shades, spots = colors
        img = new(T, T)
        img.alpha_composite(shaded(mask, *shades, False, spots, random.Random(name + " bruto")), (2, 3))
        save(outline(img), f"icons/{name}.png")
    img = new(T, T)
    img.alpha_composite(shaded("...###......|..######.##.|.###########|############|.###########|.##########.|...######.##.|....##......", *RAW_GOLD[:3], False, RAW_GOLD[3], random.Random("gold bruto")), (2, 4))
    save(outline(img), "icons/gold.png")
    for name, (light, mid, dark) in INGOTS.items():
        icon(name, ("p", [(4, 5), (13, 5), (14, 11), (1, 11)], mid), ("p", [(4, 5), (13, 5), (12, 7), (4, 7)], light), ("l", [(1, 11), (14, 11)], dark), ("l", [(13, 6), (14, 11)], dark))
    icon("compass", ("e", [1, 1, 14, 14], "#c98f2c"), ("e", [3, 3, 12, 12], "#f4ecd8"), ("p", [(8, 3), (10, 7), (6, 7)], "#e5484d"), ("p", [(7, 12), (10, 8), (6, 8)], "#56656b"), ("r", [7, 7, 8, 8], "#17121f"))
    img = new(T, T)
    img.alpha_composite(shaded(KEY, "#b8801e", "#f2c23c", "#fff0a0"), (2, 5))
    save(outline(img), "icons/key.png")
    icon("forge", ("r", [2, 2, 13, 14], "#6d7183"), ("r", [2, 2, 13, 3], "#a9b0c0"), ("r", [4, 7, 11, 14], "#2a1a1c"), ("p", [(5, 14), (5, 11), (7, 8), (9, 10), (10, 9), (10, 14)], "#e4572e"), ("p", [(6, 14), (7, 11), (9, 12), (9, 14)], "#ffd75e"))
    icon("forge_radio", ("l", [(11, 0), (11, 6)], "#c7ced6"), ("r", [1, 6, 14, 14], "#8a5232"), ("r", [1, 6, 14, 6], "#bd7c4c"), ("e", [2, 8, 7, 13], "#2a1a1c"), ("r", [4, 10, 5, 11], "#8d93a5"), ("p", [(11, 8), (13, 10), (11, 13), (9, 10)], "#a5ecff"))
    icon("elevator", ("l", [(7, 0), (7, 4)], "#c7ced6"), ("p", [(2, 5), (5, 3), (10, 3), (13, 5)], "#d99a2b"), ("r", [2, 5, 13, 14], "#56656b"), ("r", [4, 6, 11, 12], "#3a2620"), ("l", [(6, 6), (6, 12)], "#a9b8bf"), ("l", [(9, 6), (9, 12)], "#a9b8bf"))
    nugget("coal", "#15131c", "#33303f", "#8b88a3")
    icon("quartz", ("p", [(8, 1), (11, 6), (10, 13), (6, 13), (5, 6)], "#a5ecff"), ("p", [(3, 7), (5, 9), (5, 13), (3, 13), (2, 10)], "#5aa6d8"),
         ("p", [(13, 6), (14, 9), (13, 13), (11, 13), (11, 9)], "#5aa6d8"), ("l", [(8, 2), (6, 6), (7, 12)], "#ffffff"))
    icon("scrap", ("e", [3, 3, 12, 12], "#e8b93c"), ("r", [7, 1, 8, 14], "#e8b93c"), ("r", [1, 7, 14, 8], "#e8b93c"),
         ("e", [5, 5, 10, 10], "#9c7420"), ("r", [7, 7, 8, 8], "#17121f"), ("l", [(4, 5), (6, 3)], "#ffe9a0"))
    img = new(T, T)
    jump_crystal(ImageDraw.Draw(img), "#1f9e62", "#4df08f", "#e4ffb8")
    save(outline(img), "icons/crystal_impulse.png")
    icon("crystal_mining", ("p", [(7, 1), (8, 1), (10, 7), (8, 14), (7, 14), (5, 7)], "#ff5f9e"), ("p", [(1, 7), (7, 5), (14, 7), (14, 8), (7, 10), (1, 8)], "#ff5f9e"),
         ("l", [(7, 2), (5, 7)], "#ffd0e4"), ("r", [7, 7, 8, 8], "#ffffff"))
    for i, (metal, shine) in enumerate(METALS):
        icon(f"pickaxe_{i}", ("l", [(3, 13), (10, 6)], HANDLES[i], 2), ("l", [(4, 3), (8, 3), (12, 7), (12, 11)], metal, 2), ("l", [(4, 2), (8, 2)], shine))
    icon("boots", ("p", [(5, 2), (10, 2), (10, 8), (14, 10), (14, 13), (4, 13)], "#8a5232"), ("r", [4, 12, 14, 13], "#cfd8e6"), ("l", [(6, 3), (6, 10)], "#bd7c4c"),
         ("r", [5, 2, 10, 3], "#d8a070"))
    icon("backpack", ("r", [3, 5, 12, 13], "#b5713c"), ("p", [(3, 5), (5, 2), (10, 2), (12, 5)], "#d08d50"), ("r", [3, 7, 12, 7], "#7a4527"),
         ("r", [5, 9, 10, 12], "#8f552e"), ("r", [7, 7, 8, 9], "#ffd75e"))
    icon("lantern", ("r", [6, 1, 9, 2], "#8d93a5"), ("r", [4, 3, 11, 4], "#5b5e70"), ("r", [5, 5, 10, 11], "#ffc94a"), ("r", [7, 6, 8, 10], "#fffbd0"),
         ("r", [4, 12, 11, 13], "#5b5e70"))
    icon("gloves", ("p", [(4, 6), (5, 2), (11, 2), (12, 7), (11, 10), (5, 10)], "#4aa37a"), ("p", [(2, 5), (4, 6), (5, 9), (3, 8)], "#4aa37a"),
         ("r", [5, 11, 11, 13], "#e6d2a0"), ("l", [(7, 2), (7, 5)], "#2d6e54"), ("l", [(9, 2), (9, 5)], "#2d6e54"))
    icon("amulet", ("l", [(3, 1), (4, 5), (8, 8), (11, 5), (12, 1)], "#e8b93c"), ("p", [(8, 7), (11, 10), (8, 14), (7, 14), (4, 10), (7, 7)], "#a5ecff"),
         ("l", [(7, 8), (5, 10)], "#ffffff"))
    icon("helmet", ("p", [(2, 10), (3, 6), (6, 3), (9, 3), (12, 6), (13, 10)], "#f2b632"), ("r", [1, 10, 14, 11], "#c88a1e"), ("r", [7, 3, 8, 9], "#ffe07a"),
         ("r", [9, 6, 12, 8], "#fffbd0"))
    icon("visor", ("r", [1, 5, 14, 10], "#5b5e70"), ("r", [2, 6, 6, 9], "#5fd4e8"), ("r", [9, 6, 13, 9], "#5fd4e8"), ("l", [(3, 7), (4, 6)], "#ffffff"),
         ("l", [(10, 7), (11, 6)], "#ffffff"))
    icon("heart", ("e", [1, 2, 8, 9], "#e8434f"), ("e", [7, 2, 14, 9], "#e8434f"), ("p", [(1, 7), (14, 7), (8, 14), (7, 14)], "#e8434f"),
         ("r", [4, 4, 5, 5], "#ffb0b0"))


# --- Fonte ------------------------------------------------------------------
# Letras de 5x7: cada par hexadecimal é uma linha; linhas a mais descem abaixo da base.
GLYPHS = """
! 04040404000004|" 0A0A0A|# 0A0A1F0A1F0A0A|$ 040F140E051E04|% 18190204081303|& 0C12140815120D|' 0C0408|( 02040808080402
) 08040202020408|* 0004150E1504|+ 0004041F0404|, 00000000000C0408|- 0000001F|. 00000000000C0C|/ 00010204081000
0 0E11131519110E|1 040C040404040E|2 0E11010204081F|3 1F02040201110E|4 02060A121F0202|5 1F101E0101110E|6 0608101E11110E|7 1F010204080808
8 0E11110E11110E|9 0E11110F01020C|: 000C0C000C0C|; 000C0C00000C0408|< 02040810080402|= 00001F001F|> 08040201020408|? 0E110102040004
@ 0E11010D15150E|A 0E1111111F1111|B 1E11111E11111E|C 0E11101010110E|D 1C12111111121C|E 1F10101E10101F|F 1F10101E101010|G 0E11101711110F
H 1111111F111111|I 0E04040404040E|J 0702020202120C|K 11121418141211|L 1010101010101F|M 111B1515111111|N 11111915131111|O 0E11111111110E
P 1E11111E101010|Q 0E11111115120D|R 1E11111E141211|S 0F10100E01011E|T 1F040404040404|U 1111111111110E|V 11111111110A04|W 1111111515150A
X 11110A040A1111|Y 1111110A040404|Z 1F01020408101F|[ 0E08080808080E|] 0E02020202020E|_ 0000000000001F
a 00000E010F110F|b 1010161911111E|c 00000E1010110E|d 01010D1311110F|e 00000E111F100E|f 0609081C080808|g 00000F11110F010E|h 10101619111111
i 04000C0404040E|j 0200060202120C|k 10101214181412|l 0C04040404040E|m 00001A15151111|n 00001619111111|o 00000E1111110E|p 00001E11111E1010
q 00000F11110F0101|r 00001619101010|s 00000E100E011E|t 08081C08080906|u 0000111111130D|v 00001111110A04|w 0000111115150A|x 0000110A040A11
y 00001111110F010E|z 00001F0204081F|ç 00000E1010110E040C|Ç 0E11101010110E040C|ı 00000C0404040E|→ 0004021F0204|× 0000110A040A11|º 0E110E001F|• 0000000E0E0E
"""
ACCENTS = {"´": ("áéíóúÁÉÍÓÚ", "aeıouAEIOU", (0x02, 0x04)), "`": ("àÀ", "aA", (0x08, 0x04)), "^": ("âêôÂÊÔ", "aeoAEO", (0x04, 0x0A)),
           "~": ("ãõÃÕ", "aoAO", (0x0D, 0x16)), "¨": ("üÜ", "uU", (0x0A, 0x00))}
ASCENT = 10  # 7 da letra + 3 do acento das maiúsculas
LINE = 13


def web_font(rows):
    """A mesma fonte em TrueType, para a página do relatório: cada traço horizontal vira um retângulo."""
    U = 100  # unidades por pixel
    chars = sorted(rows)
    glyphs, widths = [b""], [6 * U]
    for char in chars:
        used = [x for bits in rows[char].values() for x in range(5) if bits >> (4 - x) & 1]
        left, right = (0, 4) if char.isdigit() else (min(used), max(used)) if used else (0, 2)
        boxes = []
        for y, bits in rows[char].items():
            x = 0
            while x < 5:
                start = x
                while x < 5 and bits >> (4 - x) & 1:
                    x += 1
                if x > start:
                    boxes.append(((start - left) * U, (6 - y) * U, (x - left) * U, (7 - y) * U))
                x += 1
        widths.append((right - left + 2) * U)
        if not boxes:
            glyphs.append(b"")
            continue
        points = [p for x0, y0, x1, y1 in boxes for p in ((x0, y0), (x0, y1), (x1, y1), (x1, y0))]
        xs, ys = zip(*points)
        data = struct.pack(">hhhhh", len(boxes), min(xs), min(ys), max(xs), max(ys))
        data += struct.pack(f">{len(boxes)}HH", *range(3, len(points), 4), 0) + bytes([1] * len(points))
        for axis in (xs, ys):
            data += struct.pack(f">{len(axis)}h", *(b - a for a, b in zip((0, *axis), axis)))
        glyphs.append(data + bytes(-len(data) % 4))
    loca, at = [0], 0
    for data in glyphs:
        at += len(data)
        loca.append(at)
    codes = [ord(c) for c in chars] + [0xFFFF]
    n = len(codes)
    search = 2 ** (n.bit_length() - 1)
    seg = struct.pack(">HHHH", n * 2, search * 2, search.bit_length() - 1, (n - search) * 2) + struct.pack(f">{n}H", *codes) + bytes(2) \
        + struct.pack(f">{n}H", *codes) + struct.pack(f">{n}H", *((i + 1 - c) % 65536 for i, c in enumerate(codes[:-1])), 1) + bytes(n * 2)
    cmap = struct.pack(">HHHHLHHH", 0, 1, 3, 1, 12, 4, len(seg) + 6, 0) + seg
    names = [(1, "Deep Miner"), (2, "Regular"), (3, "Deep Miner"), (4, "Deep Miner"), (6, "DeepMiner")]
    texts = [t.encode("utf-16-be") for _, t in names]
    name = struct.pack(">HHH", 0, len(names), 6 + 12 * len(names)) + b"".join(
        struct.pack(">HHHHHH", 3, 1, 0x409, k, len(t), sum(map(len, texts[:i]))) for i, ((k, _), t) in enumerate(zip(names, texts))) + b"".join(texts)
    most = max(len(d) and struct.unpack(">h", d[:2])[0] for d in glyphs)
    up, down, wide = ASCENT * U, (LINE - ASCENT) * U, max(widths)
    tables = {
        b"OS/2": struct.pack(">HhHHHhhhhhhhhhhh10B4L4sHHHhhhHHLLhhHHH", 4, 6 * U, 400, 5, 0, 650, 700, 0, 140, 650, 700, 0, 480, 50, 300, 0,
                             *[0] * 10, 1, 0, 0, 0, b"DEEP", 64, codes[0], codes[-2], up, -down, 0, up, down, 1, 0, 5 * U, 7 * U, 0, 32, 1),
        b"cmap": cmap, b"glyf": b"".join(glyphs),
        b"head": struct.pack(">LLLLHHQQhhhhHHhhh", 0x10000, 0x10000, 0, 0x5F0F3CF5, 3, LINE * U, 0, 0, 0, -down, wide, up, 0, 8, 2, 1, 0),
        b"hhea": struct.pack(">LhhhHhhhhhhhhhhhH", 0x10000, up, -down, 0, wide, 0, 0, wide, 1, 0, 0, 0, 0, 0, 0, 0, len(glyphs)),
        b"hmtx": b"".join(struct.pack(">Hh", w, struct.unpack(">h", d[2:4])[0] if d else 0) for w, d in zip(widths, glyphs)),
        b"loca": struct.pack(f">{len(loca)}L", *loca),
        b"maxp": struct.pack(">LHHHHHHHHHHHHHH", 0x10000, len(glyphs), most * 4, most, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0),
        b"name": name, b"post": struct.pack(">LLhhLLLLL", 0x30000, 0, -100, 50, 0, 0, 0, 0, 0)}
    total = lambda data: sum(struct.unpack(f">{(len(data) + 3) // 4}L", data + bytes(-len(data) % 4))) % 2 ** 32
    power = 2 ** (len(tables).bit_length() - 1)
    head = struct.pack(">LHHHH", 0x10000, len(tables), power * 16, power.bit_length() - 1, (len(tables) - power) * 16)
    offset, body = 12 + 16 * len(tables), b""
    for tag, data in sorted(tables.items()):
        head += struct.pack(">4sLLL", tag, total(data), offset + len(body), len(data))
        body += data + bytes(-len(data) % 4)
    done = bytearray(head + body)
    start = offset + body.index(tables[b"head"]) + 8
    done[start:start + 4] = struct.pack(">L", (0xB1B0AFBA - total(bytes(done))) % 2 ** 32)
    return bytes(done)


def font():
    rows = {" ": {}}
    for part in GLYPHS.strip().replace("\n", "|").split("|"):
        char, code = part[0], part[2:]
        rows[char] = {i: int(code[i * 2:i * 2 + 2], 16) for i in range(len(code) // 2)}
    for chars, bases, (first, second) in ACCENTS.values():
        for char, letter in zip(chars, bases):
            top = -3 if letter.isupper() else -1
            rows[char] = {**rows[letter], top: first, top + 1: second}
    chars = sorted(rows)
    sheet = new(16 * 8, (len(chars) // 16 + 1) * LINE)
    lines = [f'info face="DeepMiner" size={LINE} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=0 padding=0,0,0,0 spacing=0,0',
             f'common lineHeight={LINE} base={ASCENT} scaleW={sheet.width} scaleH={sheet.height} pages=1 packed=0',
             'page id=0 file="deep_miner.png"', f"chars count={len(chars)}"]
    for i, char in enumerate(chars):
        ox, oy = i % 16 * 8, i // 16 * LINE
        used = [x for bits in rows[char].values() for x in range(5) if bits >> (4 - x) & 1]
        left, right = (min(used), max(used)) if used else (0, 2)
        if char.isdigit():
            left, right = 0, 4  # números alinham em colunas
        for y, bits in rows[char].items():
            for x in range(5):
                if bits >> (4 - x) & 1:
                    sheet.putpixel((ox + x - left, oy + y + 3), (255, 255, 255, 255))
        width = right - left + 1
        lines.append(f"char id={ord(char)} x={ox} y={oy} width={width} height={LINE} xoffset=0 yoffset=0 xadvance={width + 1} page=0 chnl=15")
    sheet.save(ROOT / "fonts" / "deep_miner.png")
    page = ROOT / "reports" / "caminhos.html"
    data = base64.b64encode(web_font(rows)).decode()
    page.write_bytes(re.sub(r"(font/ttf;base64,)[^)]*", lambda found: found[1] + data, page.read_bytes().decode("utf-8")).encode("utf-8"))
    (ROOT / "fonts" / "deep_miner.fnt").write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")


if __name__ == "__main__":
    blocks()
    player()
    world()
    explosion()
    icons()
    structures()
    font()
    print("arte gerada em", ROOT)
