#!/usr/bin/env python3
"""Derinkuyu'yu tek amaca bağlar: şehrin üç hava kapağı (bir kez çalışır).

- Karanlık Galeri ile Rüzgâr Bacası uzatması (345-494) kesilir.
- 1. kapak ahırlarda, sürgü taşının ardında (74, 15); kapısı 85. sütunda (atlanan
  boşluğun önünde: kapağı açmadan inen geri çıkamaz).
- 2. kapak tonozlu salonda, iki Kandilci'nin arasında (226, 23); kapı 246.
- 3. kapak kaya kilisenin yanındaki kapalı odada (254, 43), yalnız gölge
  geçer; kapı 270. Karabasan o zaman uyanır, 320'deki sürgü taşıyla durur.
- Ana kuyunun ipi kalkar, yerine şehrin nefesi (r) gelir.
- Yağmur, yer altında olmaz: kalktı. Şırahane koridoruna çürük tahta, çukur.
Kullanım: python3 tools/derinkuyu_nefes.py
"""
import pathlib
import re

p = pathlib.Path("lib/game/maps.dart")
s = p.read_text()
a = s.index("const kMapDerinkuyu ")
b = s.index("];", a)
g = [list(r.replace("\\$", "$")) for r in re.findall(r"'([^']*)'", s[a:b])]
assert len(g) == 48 and len(g[0]) == 582


def fill(c0, r0, c1, r1, ch):
    for r in range(r0, r1 + 1):
        for c in range(c0, c1 + 1):
            g[r][c] = ch


def move(c, r, c2, was):
    assert g[r][c] == was and g[r][c2] == ".", (c, r, g[r][c], g[r][c2])
    g[r][c], g[r][c2] = ".", was


for row in g:
    for c, ch in enumerate(row):
        if ch in "<>":
            row[c] = "."
        if ch == "~":  # yer altında ot bitmez: sütunun ardına saklanılır
            row[c] = "I"
# 1. kapağın kapısı
assert all(g[r][85] == "." for r in range(12, 15)) and g[11][85] == "#"
move(85, 15, 87, "B")
fill(85, 12, 85, 15, "H")
# Şırahane koridoru: bir çukur, bir çürük tahtalı çukur.
fill(127, 20, 129, 21, ".")
fill(127, 21, 129, 21, "^")
fill(134, 20, 139, 22, ".")
fill(134, 20, 139, 20, "u")
fill(134, 22, 139, 22, "^")
# 2. kapağın kapısı
assert all(g[r][246] == "." for r in range(20, 24)) and g[19][246] == "#"
fill(246, 20, 246, 23, "H")
g[23][203] = "p"
# Kaya kilise: kapalı oda, duvar, kapı
g[43][260] = g[43][261] = "."
fill(252, 41, 258, 43, ".")
fill(270, 32, 271, 40, "#")
fill(270, 41, 270, 43, "H")
move(272, 43, 278, "z")
g[43][273] = "K"
# Sürgü taşının duvarı; kuyunun nefesi
fill(320, 32, 320, 40, "#")
move(318, 43, 321, "Z")
for r in range(48):
    if g[r][325] == "|":
        g[r][325] = "."
for r in range(5, 43):
    for c in (324, 325, 326):
        assert g[r][c] == ".", (c, r, g[r][c])
        g[r][c] = "r"
for r in (11, 19, 27):
    c = 328 if g[r][328] == "." else 322
    g[r][c] = "F"
# Uzatmanın ilk iki kesiti kalkar.
g = [row[:345] + row[495:] for row in g]
assert g[7][345] == "K"
g[7][345] = "."
for r in g:
    for c, ch in enumerate(r):
        if ch == ")":
            r[c] = "9"
head = s[a:s.index("[", a) + 1]
s = s[:a] + head + "\n" + "".join(
    "  '" + "".join(r).replace("$", "\\$") + "',\n" for r in g) + s[b:]
p.write_text(s)
print(len(g[0]))
