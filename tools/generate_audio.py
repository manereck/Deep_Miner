"""Sintetiza todos os sons do jogo. Uso: python tools/generate_audio.py (só biblioteca padrão).

Nenhuma amostra externa é usada. A saída é determinística.
"""
import math
import random
import struct
import wave
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "assets" / "audio"
RATE = 22050
TAU = math.tau


def silence(seconds):
    return [0.0] * int(seconds * RATE)


def noise(rng, seconds, low, high=0.0):
    """Ruído filtrado: low é o corte de cima (Hz) e high o de baixo."""
    out, a, b = [], 0.0, 0.0
    ka, kb = 1 - math.exp(-TAU * low / RATE), 1 - math.exp(-TAU * high / RATE)
    for _ in range(int(seconds * RATE)):
        a += ka * (rng.uniform(-1, 1) - a)
        b += kb * (a - b)
        out.append(a - b)
    return normalize(out)


def tone(seconds, start, end=None, shape="sine"):
    end = start if end is None else end
    count, phase, out = int(seconds * RATE), 0.0, []
    for i in range(count):
        phase += (start * (end / start) ** (i / count)) / RATE
        p = phase % 1.0
        out.append(math.sin(TAU * p) if shape == "sine" else (4 * abs(p - 0.5) - 1) if shape == "tri" else (0.6 if p < 0.5 else -0.6))
    return out


def env(samples, attack=0.002, decay=0.1):
    """Ataque curto e queda exponencial."""
    n = len(samples)
    out = []
    for i, s in enumerate(samples):
        t = i / RATE
        out.append(s * min(1.0, t / attack) * math.exp(-t / decay) * min(1.0, (n - i) / (0.005 * RATE)))
    return out


def normalize(samples, peak=1.0):
    top = max((abs(s) for s in samples), default=0.0) or 1.0
    return [s * peak / top for s in samples]


def mix(*parts):
    """Cada parte é (amostras, volume, atraso em segundos)."""
    size = max(int(delay * RATE) + len(samples) for samples, _, delay in parts)
    out = [0.0] * size
    for samples, volume, delay in parts:
        at = int(delay * RATE)
        for i, s in enumerate(samples):
            out[at + i] += s * volume
    return out


def save(name, samples, peak):
    data = normalize(samples, peak)
    OUT.mkdir(parents=True, exist_ok=True)
    with wave.open(str(OUT / f"{name}.wav"), "wb") as file:
        file.setnchannels(1)
        file.setsampwidth(2)
        file.setframerate(RATE)
        file.writeframes(b"".join(struct.pack("<h", int(s * 32767)) for s in data))


def bell(freq, seconds, decay):
    return env(mix((tone(seconds, freq), 1.0, 0), (tone(seconds, freq * 2.76), 0.35, 0), (tone(seconds, freq * 5.4), 0.12, 0)), 0.002, decay)


def grains(rng, count, spread, low, high, volume):
    """Estalinhos soltos: terra que esfarela, folhas, cascalho."""
    return [(env(noise(rng, 0.02, low, high), 0.001, rng.uniform(0.002, 0.006)), volume * rng.uniform(0.4, 1.0), rng.uniform(0.0, spread)) for _ in range(count)]


def steps(rng):
    """Quatro passos por material. Terra e grama têm ataque macio; só a madeira soa oca."""
    for i in range(4):
        v = rng.uniform(0.9, 1.12)
        save(f"step_dirt_{i}", mix((env(noise(rng, 0.13, 420 * v, 60), 0.012, 0.03), 0.7, 0), *grains(rng, 9, 0.07, 2600, 500, 0.5)), 0.32)
        save(f"step_grass_{i}", mix((env(noise(rng, 0.16, 6500, 1800 * v), 0.02, 0.035), 0.6, 0), (env(noise(rng, 0.1, 350, 50), 0.01, 0.025), 0.5, 0),
                                    *grains(rng, 6, 0.09, 7000, 2500, 0.35)), 0.24)
        save(f"step_stone_{i}", mix((env(noise(rng, 0.05, 6000, 1300 * v), 0.0008, 0.006), 1.0, 0), (env(tone(0.05, 950 * v, 700 * v), 0.001, 0.008), 0.35, 0),
                                    (env(noise(rng, 0.07, 3500, 900), 0.006, 0.014), 0.4, 0.035)), 0.3)
        save(f"step_ore_{i}", mix((env(noise(rng, 0.05, 6000, 1300 * v), 0.0008, 0.006), 1.0, 0), (env(tone(0.12, 1850 * v), 0.001, 0.025), 0.22, 0),
                                  (env(tone(0.12, 2930 * v), 0.001, 0.018), 0.12, 0), *grains(rng, 4, 0.06, 5000, 1200, 0.4)), 0.3)
        save(f"step_coal_{i}", mix((env(noise(rng, 0.08, 1500, 250), 0.004, 0.015), 0.5, 0), *grains(rng, 14, 0.1, 5000, 1000, 0.8)), 0.3)
        save(f"step_wood_{i}", mix((env(tone(0.12, 215 * v, 180 * v), 0.001, 0.025), 1.0, 0), (env(tone(0.09, 470 * v), 0.001, 0.014), 0.5, 0),
                                   (env(noise(rng, 0.04, 2500, 300), 0.001, 0.006), 0.5, 0)), 0.34)
        save(f"step_metal_{i}", mix((env(tone(0.2, 610 * v), 0.001, 0.045), 0.7, 0), (env(tone(0.2, 1490 * v), 0.001, 0.035), 0.45, 0),
                                    (env(tone(0.15, 2370 * v), 0.001, 0.02), 0.25, 0), (env(noise(rng, 0.03, 5000, 800), 0.001, 0.005), 0.7, 0)), 0.26)
        save(f"step_crystal_{i}", mix((bell(1980 * v, 0.22, 0.045), 0.5, 0), (env(noise(rng, 0.04, 8000, 2500), 0.001, 0.005), 0.8, 0)), 0.22)


def effects(rng):
    for i in range(3):
        noise(rng, 0.09, 1)  # passo antigo: mantém o sorteio dos outros sons
        ring = 1500 + i * 190
        save(f"pick_{i}", mix((env(noise(rng, 0.1, 5000, 700), 0.001, 0.016), 0.8, 0), (env(tone(0.12, ring), 0.001, 0.03), 0.4, 0),
                              (env(tone(0.1, 190, 110), 0.001, 0.03), 0.7, 0)), 0.5)
    save("jump", env(tone(0.16, 210, 430, "tri"), 0.006, 0.07), 0.35)
    save("land", mix((env(noise(rng, 0.2, 500, 40), 0.002, 0.05), 1.0, 0), (env(tone(0.2, 120, 55), 0.002, 0.06), 0.9, 0)), 0.6)
    save("hurt", mix((env(tone(0.25, 330, 120, "square"), 0.004, 0.09), 0.6, 0), (env(noise(rng, 0.15, 1400, 100), 0.002, 0.04), 0.6, 0)), 0.55)
    crumble = [(env(noise(rng, 0.09, 1600, 150), 0.001, 0.02), rng.uniform(0.3, 0.8), rng.uniform(0.02, 0.18)) for _ in range(7)]
    save("break", mix((env(noise(rng, 0.25, 1200, 60), 0.001, 0.06), 1.0, 0), (env(tone(0.15, 150, 70), 0.001, 0.05), 0.8, 0), *crumble), 0.6)
    save("collect", mix((env(tone(0.09, 880, None, "tri"), 0.002, 0.05), 0.8, 0), (env(tone(0.16, 1320, None, "tri"), 0.002, 0.06), 0.8, 0.06)), 0.4)
    save("deny", mix((env(tone(0.11, 185, None, "square"), 0.004, 0.08), 0.8, 0), (env(tone(0.16, 139, None, "square"), 0.004, 0.09), 0.8, 0.12)), 0.35)
    save("buy", mix(*[(bell(f, 0.5, 0.14), 0.7, i * 0.08) for i, f in enumerate((523, 659, 784, 1047))]), 0.5)
    save("deposit", mix((bell(392, 0.4, 0.12), 0.8, 0), (bell(587, 0.6, 0.18), 0.8, 0.1)), 0.42)
    save("crystal", mix(*[(bell(f, 1.1, 0.35), 0.6, i * 0.05) for i, f in enumerate((740, 988, 1245, 1661, 2217))]), 0.5)
    save("menu", env(tone(0.06, 620, 760, "tri"), 0.002, 0.03), 0.25)
    boom = [math.tanh(s * 3.0) for s in env(noise(rng, 1.6, 420), 0.002, 0.38)]
    save("explosion", mix((boom, 1.0, 0), (env(tone(1.2, 90, 28), 0.002, 0.35), 1.0, 0), (env(noise(rng, 0.3, 6000, 500), 0.001, 0.05), 0.7, 0)), 0.95)
    save("death", mix(*[(env(tone(0.5, f, f * 0.94, "tri"), 0.01, 0.22), 0.8, i * 0.2) for i, f in enumerate((392, 330, 262, 175))]), 0.6)


def looped(samples, fade=1.0):
    """Cruza o fim com o começo, para repetir sem estalo."""
    n = int(fade * RATE)
    body = samples[:-n]
    tail = samples[-n:]
    for i in range(n):
        t = i / n
        body[i] = body[i] * math.sqrt(t) + tail[i] * math.sqrt(1 - t)
    return body


def swell(samples, period, depth, phase=0.0):
    return [s * (1 - depth / 2 + depth / 2 * math.sin(TAU * i / RATE / period + phase)) for i, s in enumerate(samples)]


def chirp(seconds, start, end):
    """Pio: entra e sai suave, sem clique."""
    samples = tone(seconds, start, end)
    return [s * math.sin(math.pi * i / len(samples)) ** 1.5 for i, s in enumerate(samples)]


def surface(rng):
    """Entardecer sem vento: aves e grilos espaçados, com silêncio entre eles. O fim emenda no começo."""
    size = 40.0
    out = silence(size)

    def add(samples, volume, at):
        first = int(at * RATE)
        for i, s in enumerate(samples):
            out[(first + i) % len(out)] += s * volume

    def whistle(f):
        return [(chirp(0.22, f, f * 1.12), 0.0), (chirp(0.3, f * 1.33, f * 1.2), 0.3)]

    def trill(f):
        return [(chirp(0.05, f * 1.15, f * 0.95), i * 0.075) for i in range(rng.randint(6, 9))]

    def falling(f):
        return [(chirp(0.11, f * (1.3 - i * 0.1), f * (1.15 - i * 0.1)), i * 0.17) for i in range(4)]

    def pair(f):
        return [(chirp(0.08, f, f * 1.35), 0.0), (chirp(0.1, f * 1.3, f * 0.95), 0.13)]

    for i, (song, f) in enumerate(((whistle, 1900), (pair, 2900), (trill, 3100), (falling, 2300), (pair, 2600), (whistle, 2150), (trill, 2700), (falling, 2600))):
        at = i * size / 8 + rng.uniform(0.0, 2.6)
        near = rng.uniform(0.45, 1.0)
        for note, delay in song(f * rng.uniform(0.94, 1.06)):
            for echo, scale in ((0.0, 1.0), (0.13, 0.22), (0.27, 0.1)):  # eco leve, de espaço aberto
                add(note, near * scale, at + delay + echo)
    for i in range(5):
        at, f = i * size / 5 + rng.uniform(2.0, 5.0), rng.uniform(3900, 4300)
        count = rng.randint(4, 6)
        for j in range(count):
            for pulse in range(3):
                add(chirp(0.022, f, f), 0.13 * math.sin(math.pi * (j + 0.5) / count), at + j * 0.42 + pulse * 0.034)
    save("ambient_surface", out, 0.22)


def cave(size, parts, wet, decay=0.8, tail=5.0):
    """Eco de caverna (combs e passa-tudo de Schroeder). O rastro do fim volta no começo: o ciclo não tem emenda."""
    dry = mix((silence(size + tail), 0, 0), *parts)
    total = [0.0] * len(dry)
    for seconds in (0.0713, 0.0831, 0.0977, 0.1129):
        delay, soft = int(seconds * RATE), 0.0
        line = [0.0] * len(dry)
        for i, s in enumerate(dry):
            if i >= delay:
                soft += 0.45 * (line[i - delay] - soft)  # cada reflexão perde agudos na pedra
            line[i] = s + decay * soft
            total[i] += line[i] - s
    for seconds in (0.0127, 0.0041):
        delay = int(seconds * RATE)
        source, total = total, [0.0] * len(dry)
        for i, s in enumerate(source):
            total[i] = -0.6 * s + (source[i - delay] + 0.6 * total[i - delay] if i >= delay else 0.0)
    out = [s + w * wet for s, w in zip(dry, total)]
    count = int(size * RATE)
    for i in range(count, len(out)):
        out[i - count] += out[i]
    return out[:count]


def mine(rng):
    """Caverna: quase silêncio, gotas com eco longo e pedrinhas ao longe. Sem ruído contínuo."""
    size, parts = 40.0, []
    for i in range(9):
        at, f = i * size / 9 + rng.uniform(0.0, 3.0), rng.uniform(620, 1250)
        near = rng.uniform(0.35, 1.0)
        for j in range(rng.choice((1, 1, 2, 3))):
            parts.append((env(tone(0.09, f * (1 - j * 0.06), f * 1.7), 0.002, 0.018), near * 0.75 ** j, at + j * rng.uniform(0.28, 0.5)))
    for at in (11.5, 29.0):  # pedrinhas rolando
        parts += [(env(noise(rng, 0.04, 2200, 350), 0.001, 0.008), 0.55 * rng.uniform(0.4, 1.0) * 0.85 ** j, at + j * 0.11 + rng.uniform(0, 0.06)) for j in range(8)]
    save("ambient_mine", cave(size, parts, 0.3, 0.68), 0.2)


def scrapyard(rng):
    """Caverna das sucatas: só um zumbido morno e, de vez em quando, uma engrenagem girando devagar."""
    size, parts = 36.0, []
    hum = [0.0] * int(size * RATE)
    for f, volume in ((131, 0.5), (196, 0.35), (262, 0.18)):  # dó e sol: zumbido morno
        f = round(f * size) / size  # ciclos inteiros: emenda perfeita
        for i in range(len(hum)):
            hum[i] += volume * (0.8 + 0.2 * math.sin(TAU * i / RATE / 12.0)) * math.sin(TAU * f * i / RATE)
    for start in (5.0, 17.0, 29.0):  # engrenagem girando devagar
        for j in range(8):
            click = mix((env(noise(rng, 0.02, 3000, 700), 0.001, 0.003), 0.5, 0), (env(tone(0.05, 392 if j % 2 else 330), 0.002, 0.012), 0.6, 0))
            parts.append((click, 0.3 * math.sin(math.pi * (j + 0.5) / 8), start + j * 0.32))
    wet = cave(size, parts, 0.22, 0.6)
    save("ambient_complex", [w + 0.07 * h for w, h in zip(wet, hum)], 0.062)


def loops(rng):
    save("fuse", looped([s * rng.uniform(0.5, 1.0) for s in noise(rng, 1.3, 7000, 2500)], 0.3), 0.3)
    size = 13.0
    for _ in range(6):  # superfície antiga: mantém o sorteio dos outros ambientes
        rng.uniform(0, 1), rng.uniform(0, 1), rng.randint(2, 4)
    noise(rng, size, 1)

    noise(rng, size, 1), [rng.uniform(0, 1) for _ in range(10)]  # caverna antiga: idem
    pads = [(swell(tone(size, f), p, 1.0, p), 0.2, 0) for f, p in ((220, 6.0), (330, 4.0), (415, 3.0), (554, 12.0))]
    glints = [(bell(rng.choice((1109, 1319, 1661, 2217)), 1.5, 0.5), 0.12, rng.uniform(1.2, size - 3.0)) for _ in range(6)]
    save("ambient_crystal", looped(mix(*pads, *glints)), 0.26)


def golden(rng):
    """Golden: um acorde morno e bem baixo, que respira devagar, e raras pedrinhas com eco. Sem chiado e sem notas soltas."""
    size, parts = 36.0, []
    pad = [0.0] * int(size * RATE)
    for f, volume, period in ((98, 0.5, 18.0), (147, 0.34, 12.0), (196, 0.2, 9.0), (247, 0.1, 18.0)):
        f = round(f * size) / size  # ciclos inteiros: emenda perfeita
        for i in range(len(pad)):
            pad[i] += volume * (0.7 + 0.3 * math.sin(TAU * i / RATE / period)) * math.sin(TAU * f * i / RATE)
    for at in (8.0, 25.0):
        parts += [(env(noise(rng, 0.04, 1800, 300), 0.001, 0.008), 0.5 * 0.8 ** j, at + j * 0.13 + rng.uniform(0, 0.07)) for j in range(6)]
    wet = cave(size, parts, 0.25, 0.65)
    save("ambient_golden", [w + 0.09 * p for w, p in zip(wet, pad)], 0.075)


def machines(rng):
    save("chest", mix((env(tone(0.3, 170, 250, "tri"), 0.03, 0.12), 0.35, 0), (env(tone(0.12, 215, 180), 0.001, 0.03), 0.9, 0.16),
                      (env(noise(rng, 0.06, 2500, 400), 0.001, 0.012), 0.5, 0.16), (bell(784, 0.5, 0.14), 0.3, 0.24)), 0.45)
    clack = [(mix((env(tone(0.09, 520), 0.001, 0.02), 0.6, 0), (env(noise(rng, 0.04, 3500, 700), 0.001, 0.007), 0.8, 0)), v, at) for v, at in ((0.8, 0), (1.0, 0.13))]
    save("unlock", mix(*clack, (bell(988, 0.6, 0.16), 0.35, 0.2)), 0.42)
    ratchet = [(env(tone(0.05, 300 + 14 * j), 0.001, 0.012), 0.45, 0.12 + j * 0.085) for j in range(9)]
    save("elevator", mix((env(tone(1.1, 70, 130, "tri"), 0.12, 0.45), 0.7, 0), *ratchet, (bell(659, 0.8, 0.22), 0.5, 0.95)), 0.45)
    hit = lambda v: mix((env(tone(0.4, 1240), 0.001, 0.07), 0.45, 0), (env(tone(0.4, 2110), 0.001, 0.045), 0.25, 0), (env(tone(0.12, 180, 110), 0.001, 0.03), 0.8, 0))
    save("forge", mix((hit(1), 0.9, 0), (hit(1), 0.6, 0.24)), 0.36)



def crumble(rng):
    """Tábuas caindo: batidas secas de madeira, cada vez mais espaçadas e fracas."""
    parts, at = [(env(tone(0.25, 130, 60), 0.002, 0.07), 1.0, 0.0)], 0.03
    for i in range(9):
        pitch = rng.uniform(170, 330)
        knock = mix((env(tone(0.09, pitch, pitch * 0.8, "tri"), 0.001, 0.018), 1.0, 0), (env(noise(rng, 0.03, 1500, 200), 0.001, 0.006), 0.5, 0))
        parts.append((knock, 0.9 - i * 0.075, at))
        at += rng.uniform(0.03, 0.06) + i * 0.012
    save("crumble", mix(*parts), 0.5)


if __name__ == "__main__":
    steps(random.Random("passos"))
    effects(random.Random("efeitos"))
    surface(random.Random("superfície"))
    mine(random.Random("caverna"))
    scrapyard(random.Random("sucatas"))
    loops(random.Random("ambiente"))
    golden(random.Random("golden"))
    machines(random.Random("máquinas"))
    crumble(random.Random("desmoronar"))
    print("sons gerados em", OUT)
