#!/usr/bin/env python3
"""Kaf'a üç vadi ekler (bir kez çalışır): Simurg'un Tüyleri'nin kapısından
(264) sonra, Otuz Kuş'tan önce. Attar'ın Mantıku't-Tayr'ındaki yedi
vadiden (Hayret Vadisi bölümde zaten var):

1. Talep Vadisi: gölge tahtasından köprüler (kavanozu örtüp çömelerek
   geçilir, ışık onları siler) ve duvarın tepesine taşıyan rüzgâr akımı
   (`r`, süzülürken yükseltir); tepede ikinci, yüksek gölge köprüsü.
2. Marifet Vadisi: dikenli derin yarığın üstünde gidip gelen kayalar
   (`R` yatay, `V` dikey); sonda yükselten rüzgâr.
3. İstiğna Vadisi: iki Kandilci yolu tutar. İki çözüm: aşağıda gölgelerde
   (`I`) bekleyip geçmek ya da rüzgârla yukarı çıkıp çürük tahtalardan
   (`u`) aşmak.

Sonraki sütunlar kaydırılır: harita, bölüm tanımındaki kuş köprüsü,
fısıltı planındaki ağaç sütunları ve testlerdeki sabit konumlar.
Bölge adları ve fısıltılar levels.dart'a ayrıca eklenir.
Kullanım: python3 tools/kaf_uzatma.py
"""
import pathlib
import re

AT = 266
N = 240
ROWS = 24
FLOOR = 18  # ilk katı satır; yürünen satır 17


def build() -> list[list[str]]:
    g = [["."] * N for _ in range(ROWS)]
    for r in range(FLOOR, ROWS):
        for c in range(N):
            g[r][c] = "#"

    def fill(c0, r0, c1, r1, ch="#"):
        for r in range(r0, r1 + 1):
            for c in range(c0, c1 + 1):
                g[r][c] = ch

    def put(c, r, ch):
        assert g[r][c] == ".", (c, r, g[r][c], ch)
        g[r][c] = ch

    def pit(c0, c1):
        fill(c0, FLOOR, c1, ROWS - 1, ".")
        fill(c0, ROWS - 1, c1, ROWS - 1, "^")

    # ------------------------------------------------ 1 · Talep Vadisi
    put(2, 17, "K"); put(3, 17, "p"); put(5, 17, ")"); put(7, 17, "B")
    # Alçak gölge köprüsü.
    pit(11, 20)
    fill(11, FLOOR, 20, FLOOR, "n")
    # Alçak tavan: köprüde zıplanmaz, süzülünmez; çömelerek geçilir.
    fill(10, 12, 21, 16)
    put(23, 17, "F")
    # Duvar ve önündeki rüzgâr akımı: süzülen yükselir, tepeye konar.
    fill(26, 4, 27, 17, "r")
    fill(29, 6, 33, 17)
    put(31, 5, "B")
    # Tepeden yüksek gölge köprüsü, altında yarık.
    pit(34, 47)
    fill(34, 6, 44, 6, "n")
    fill(34, 0, 44, 4)
    fill(45, 6, 48, 23)
    put(47, 5, "F")
    # İniş: basamaklar.
    fill(49, 10, 51, 23)
    fill(52, 14, 54, 23)
    put(60, 17, "B")

    # ------------------------------------------------ 2 · Marifet Vadisi
    put(74, 17, "K"); put(75, 17, "p"); put(77, 17, "["); put(79, 17, "F")
    pit(84, 140)
    # Yatay kaya yarığın ağzında; karşıda ada.
    put(85, 17, "R")
    fill(94, 18, 96, 23)
    put(95, 17, "B")
    # Dikey kaya yükseltir; yüksek çıkıntı.
    put(100, 17, "V")
    fill(104, 14, 108, 23)
    put(106, 13, "F")
    # Çıkıntıdan inen yatay kaya; ada.
    put(111, 15, "R")
    fill(120, 16, 122, 23)
    put(121, 15, "B")
    # Rüzgâr: yarığın dibinden yükselir, yüksek taşa taşır.
    fill(126, 5, 127, 22, "r")
    fill(130, 9, 140, 23)
    put(134, 8, "F")
    put(138, 8, "B")
    # Taştan aşağı: zemin.
    fill(141, 12, 143, 17)

    # ------------------------------------------------ 3 · İstiğna Vadisi
    put(150, 17, "K"); put(151, 17, "p"); put(153, 17, "]"); put(155, 17, "F")
    put(157, 17, "F")
    # Aşağıda iki Kandilci ve gölgeler.
    for c in (166, 178, 190, 202, 214):
        put(c, 17, "I")
    put(172, 17, "G"); put(196, 17, "G")
    # Yukarı yol: rüzgârla çıkılır, çürük tahtalardan geçilir.
    fill(160, 5, 161, 16, "r")
    fill(163, 8, 166, 8, "=")
    fill(167, 8, 176, 8, "u")
    fill(177, 8, 180, 8, "=")
    fill(181, 8, 192, 8, "u")
    fill(193, 8, 196, 8, "=")
    fill(197, 8, 208, 8, "u")
    fill(209, 8, 214, 8, "=")
    put(211, 7, "F")
    put(224, 17, "B")
    put(232, 17, "B")
    return g


def shift_test(path: str, pats: list[str]) -> None:
    """Testlerdeki AT'den sonraki sabit sütunları N kaydırır."""
    p = pathlib.Path(path)
    t = p.read_text()
    for pat in pats:
        def sub(m):
            v = float(m.group(1))
            if v < AT:
                return m.group(0)
            nv = v + N
            txt = f"{nv:g}" if "." in m.group(1) else str(int(nv))
            return m.group(0).replace(m.group(1), txt, 1)
        t, n = re.subn(pat, sub, t)
        assert n, (path, pat)
    p.write_text(t)


def main() -> None:
    maps = pathlib.Path("lib/game/maps.dart")
    s = maps.read_text()
    a = s.index("const kMapKaf ")
    b = s.index("];", a)
    rows = [r.replace("\\$", "$") for r in re.findall(r"'([^']*)'", s[a:b])]
    assert len(rows) == ROWS and len(rows[0]) == 381, (len(rows), len(rows[0]))
    for r in range(ROWS):
        assert rows[r][AT] == ("#" if r >= FLOOR else "."), (r, rows[r][AT])
    g = build()
    new = [rows[r][:AT] + "".join(g[r]) + rows[r][AT:] for r in range(ROWS)]
    head = s[a:s.index("[", a) + 1]
    s = s[:a] + head + "\n" + "".join(
        f"  '{r.replace('$', chr(92) + '$')}',\n" for r in new) + s[b:]
    maps.write_text(s)

    lv = pathlib.Path("lib/game/levels.dart")
    t = lv.read_text()
    old = "birdBridges: [(273, 325, 16)],"
    assert old in t
    lv.write_text(t.replace(old, f"birdBridges: [({273 + N}, {325 + N}, 16)],"))

    plan = pathlib.Path("lib/game/anlatim_plani.dart")
    t = plan.read_text()
    i = t.index("  3: {")
    j = t.index("  },", i)
    blk = re.sub(r"WhisperPlace\.agac, (\d+)\)",
                 lambda m: f"WhisperPlace.agac, {int(m.group(1)) + (N if int(m.group(1)) >= AT else 0)})",
                 t[i:j])
    plan.write_text(t[:i] + blk + t[j:])

    shift_test("test/kaf_vadi_test.dart",
               [r"b\.position\.x > (\d+) \* kTile", r"b\.position\.x < (\d+) \* kTile",
                r"w\.position\.x > (\d+) \* kTile"])
    shift_test("test/physics_test.dart",
               [r"place\(game, 3, (\d+), 12\)", r"Vector2\((358) \* kTile, 12",
                r"Vector2\((358) \* kTile, 17", r"Vector2\((359\.6) \* kTile, 17"])

    for r in range(ROWS):
        print(f"{r:2d}", new[r][AT - 4:AT + N + 6])


if __name__ == "__main__":
    main()
