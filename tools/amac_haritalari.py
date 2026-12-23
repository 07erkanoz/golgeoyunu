#!/usr/bin/env python3
"""Amaç ve biniş düzenlemeleri (bir kez çalışır): Ağrı, Kar Yolu, Gün
Doğumu, Konya, Erlik, Gemi. Görevlerin yerleri levels.dart breathLids'te,
binişler rides'ta; burada yalnız haritanın değişen kareleri.
Kullanım: python3 tools/amac_haritalari.py
"""
import pathlib
import re

P = pathlib.Path("lib/game/maps.dart")
S = P.read_text()


def oku(ad):
    a = S.index(f"const {ad} ")
    b = S.index("];", a)
    return [list(r.replace("\\$", "$")) for r in re.findall(r"'([^']*)'", S[a:b])]


def yaz(ad, g):
    global S
    a = S.index(f"const {ad} ")
    b = S.index("];", a)
    assert len({len(r) for r in g}) == 1
    S = S[: S.index("[", a) + 1] + "\n" + "".join(
        "  '" + "".join(r).replace("$", "\\$") + "',\n" for r in g) + S[b:]


def dol(g, c0, r0, c1, r1, ch):
    for r in range(r0, r1 + 1):
        for c in range(c0, c1 + 1):
            g[r][c] = ch


def tasi(g, c, r, c2, r2, ch):
    assert g[r][c] == ch and g[r2][c2] == ".", (c, r, g[r][c], g[r2][c2])
    g[r][c], g[r2][c2] = ".", ch


def cukur(g, c0, c1, zemin, dip):
    """Zemini [zemin] satırından [dip]e kadar açar, dibine diken."""
    dol(g, c0, zemin, c1, dip, ".")
    dol(g, c0, dip, c1, dip, "^")


# ---------------------------------------------------------------- Ağrı
g = oku("kMapAgri")
dol(g, 292, 11, 292, 16, "|")                   # manastırın damına ip
g[10][285] = "G"; g[10][270] = "F"
dol(g, 405, 15, 407, 16, "#")                   # ikinci ateşin kayası
dol(g, 408, 13, 411, 16, "#")
dol(g, 412, 11, 418, 16, "#")
dol(g, 419, 14, 421, 16, "#")
for c in (515, 516, 526, 534, 535):             # kızak yolu boşalır
    g[16][c] = "."
for c in range(496, 553):                       # sarkıtlar atlayana düşmesin
    if g[11][c] == "i":
        g[11][c] = "."
cukur(g, 506, 509, 17, 19)
cukur(g, 520, 523, 17, 19)
cukur(g, 536, 539, 17, 19)
yaz("kMapAgri", g)

# ------------------------------------------------------------ Kar Yolu
g = oku("kMapKarYolu")
tasi(g, 509, 19, 523, 19, "I"); tasi(g, 510, 19, 524, 19, "I")
tasi(g, 521, 19, 531, 19, "G")
cukur(g, 503, 506, 20, 22)
cukur(g, 512, 515, 20, 22)
yaz("kMapKarYolu", g)

# --------------------------------------------------------------- Erlik
g = oku("kMapErlik")
tasi(g, 527, 30, 531, 29, "F") if g[29][531] == "." else None
assert g[30][517] == "."
g[30][517] = "K"
cukur(g, 525, 527, 31, 33)                      # kanatsız: üç kare
cukur(g, 535, 537, 31, 33)
yaz("kMapErlik", g)

# ---------------------------------------------------------------- Gemi
g = oku("kMapGemi")
assert g[7][594] == "." and all(g[8][c] == "#" for c in range(590, 624))
g = [r[:600] + [r[600]] * 44 + r[600:] for r in g]
g[7][594] = "K"
cukur(g, 607, 610, 8, 10)
cukur(g, 619, 623, 8, 10)
cukur(g, 631, 635, 8, 10)
yaz("kMapGemi", g)

# --------------------------------------------------------------- Konya
g = oku("kMapKonya")
for r in range(17, 43):                         # semâ rüzgârı
    for c in (409, 410, 411):
        if g[r][c] == ".":
            g[r][c] = "r"
yaz("kMapKonya", g)
P.write_text(S)
