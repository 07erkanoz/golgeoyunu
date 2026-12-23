#!/usr/bin/env python3
"""Peri Bacaları'na amaç ve engel (bir kez çalışır).

- Üç güvercinlik (levels.dart breathLids): uzun bacanın tepesi, tüneklerin
  sonu, bağın en üst terası. Üçü de açılınca kuşlar Uçhisar'ın dibinden
  tepesine yükselir (`r`, breathShaft).
- Albastı'nın Bağı: düz yol yerine taş duvarlı bağ terasları, dikenli
  çukurlar, çürük tahta.
- Uçhisar Kalesi: dışarıdaki 22 karelik tek ip yerine kalenin içinde üç kat
  oda, içlerinde Kandilci ve gölge; iplerle bir sağdan bir soldan çıkılır.
Kullanım: python3 tools/peri_guvercinlik.py
"""
import pathlib
import re

p = pathlib.Path("lib/game/maps.dart")
s = p.read_text()
a = s.index("const kMapPeri ")
b = s.index("];", a)
g = [list(r.replace("\\$", "$")) for r in re.findall(r"'([^']*)'", s[a:b])]
assert len(g) == 30 and len(g[0]) == 688, (len(g), len(g[0]))


def fill(c0, r0, c1, r1, ch="#"):
    for r in range(r0, r1 + 1):
        for c in range(c0, c1 + 1):
            g[r][c] = ch


def put(c, r, ch):
    assert g[r][c] == ".", (c, r, g[r][c], ch)
    g[r][c] = ch


# ------------------------------------------------------- Albastı'nın Bağı
fill(480, 20, 548, 25, ".")       # sarkan ipler kalkar
fill(490, 26, 493, 28, "."); fill(490, 28, 493, 28, "^")
fill(494, 24, 503, 25)                              # 1. teras (yol 23)
fill(504, 24, 507, 28, "."); fill(504, 28, 507, 28, "^")
fill(508, 22, 516, 25)                              # 2. teras (yol 21)
fill(517, 26, 521, 28, "."); fill(517, 28, 521, 28, "^")
fill(517, 22, 521, 22, "u")                         # çürük tahta
fill(522, 22, 529, 25)                              # 3. teras (yol 21)
fill(530, 26, 533, 28, "."); fill(530, 28, 533, 28, "^")
fill(534, 24, 541, 25)                              # 4. teras (yol 23)
put(498, 23, "F"); put(528, 21, "F"); put(545, 25, "B")

# ----------------------------------------------------------- Uçhisar Kalesi
fill(641, 4, 687, 25)                               # kaleyi doldur
fill(641, 4, 641, 18, ".")
fill(641, 19, 641, 25, "|")                         # dışarıdan ilk kata
fill(642, 18, 661, 21, ".")                         # 1. kat (yol 21)
fill(660, 13, 660, 21, "|")
fill(642, 12, 661, 15, ".")                         # 2. kat (yol 15)
fill(660, 13, 660, 17, "|")
fill(643, 7, 643, 15, "|")
fill(642, 6, 661, 9, ".")                           # 3. kat (yol 9)
fill(643, 7, 643, 11, "|")
fill(660, 3, 660, 9, "|")
put(648, 21, "I"); put(654, 21, "G")
put(652, 15, "I"); put(647, 15, "F"); put(656, 15, "I"); put(650, 15, "G")
put(652, 9, "F")
# Kuşların yükseldiği yer: kalenin dibi, köprünün bittiği yer.
for r in range(1, 25):
    for c in (638, 639, 640):
        put(c, r, "r")
head = s[a:s.index("[", a) + 1]
s = s[:a] + head + "\n" + "".join(
    "  '" + "".join(r).replace("$", "\\$") + "',\n" for r in g) + s[b:]
p.write_text(s)
