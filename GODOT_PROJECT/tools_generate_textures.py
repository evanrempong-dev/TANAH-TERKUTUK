#!/usr/bin/env python3
"""Tekstur prosedural TANAH TERKUTUK (kayu, genteng, tanah, plester, rumput).
Dijalankan manual saat tekstur perlu dibuat ulang: python3 tools_generate_textures.py
Hasil PNG 512x512 di assets/textures/, diimpor Godot sebagai tekstur ETC2/ASTC untuk Android."""
import random
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(__file__).parent / "assets" / "textures"
OUT.mkdir(parents=True, exist_ok=True)
S = 512
rng = random.Random(1948)


def noise(draw, base, spread, count=9000, size=3):
    for _ in range(count):
        x, y = rng.randrange(S), rng.randrange(S)
        d = rng.randint(-spread, spread)
        c = tuple(max(0, min(255, v + d)) for v in base)
        draw.rectangle([x, y, x + size, y + size], fill=c)


def save(img, name):
    img.save(OUT / name)
    print(name)


# Papan kayu vertikal lapuk
img = Image.new("RGB", (S, S), (96, 72, 50)); d = ImageDraw.Draw(img)
for x in range(0, S, 64):
    tone = rng.randint(-14, 14)
    d.rectangle([x, 0, x + 62, S], fill=(96 + tone, 72 + tone, 50 + tone))
    d.line([x, 0, x, S], fill=(52, 38, 26), width=3)
    for _ in range(26):  # serat kayu
        gx = x + rng.randrange(4, 60)
        d.line([gx, 0, gx + rng.randint(-4, 4), S], fill=(78 + tone, 56 + tone, 38 + tone), width=1)
noise(d, (96, 72, 50), 16, 5000)
save(img, "wood_planks.png")

# Genteng tanah liat
img = Image.new("RGB", (S, S), (110, 58, 40)); d = ImageDraw.Draw(img)
for row in range(0, S, 42):
    offset = 32 if (row // 42) % 2 else 0
    for x in range(-64, S, 64):
        tone = rng.randint(-18, 18)
        d.rounded_rectangle([x + offset, row, x + offset + 60, row + 46], 14,
                            fill=(118 + tone, 62 + tone, 42 + tone), outline=(70, 36, 26), width=3)
        d.arc([x + offset + 6, row + 4, x + offset + 54, row + 40], 200, 340,
              fill=(150 + tone, 88 + tone, 60 + tone), width=3)
noise(d, (110, 58, 40), 14, 4000)
save(img, "roof_tiles.png")

# Jalan tanah becek
img = Image.new("RGB", (S, S), (84, 68, 52)); d = ImageDraw.Draw(img)
noise(d, (84, 68, 52), 22, 16000, 4)
for _ in range(90):  # kerikil & genangan gelap
    x, y, r = rng.randrange(S), rng.randrange(S), rng.randrange(3, 16)
    c = (58, 48, 40) if rng.random() < 0.5 else (118, 104, 86)
    d.ellipse([x - r, y - r // 2, x + r, y + r // 2], fill=c)
save(img, "dirt_road.png")

# Dinding plester tua
img = Image.new("RGB", (S, S), (168, 156, 138)); d = ImageDraw.Draw(img)
noise(d, (168, 156, 138), 13, 12000, 4)
for _ in range(26):  # noda lembap
    x, y, r = rng.randrange(S), rng.randrange(S), rng.randrange(14, 60)
    d.ellipse([x - r, y - r, x + r, y + r], fill=(146, 136, 118))
save(img, "wall_plaster.png")

# Tanah berumput
img = Image.new("RGB", (S, S), (52, 66, 38)); d = ImageDraw.Draw(img)
noise(d, (52, 66, 38), 18, 14000, 3)
for _ in range(2600):  # helai rumput
    x, y = rng.randrange(S), rng.randrange(S)
    d.line([x, y, x + rng.randint(-3, 3), y - rng.randrange(5, 13)],
           fill=(rng.randint(56, 96), rng.randint(88, 128), rng.randint(40, 64)), width=1)
save(img, "grass_ground.png")
