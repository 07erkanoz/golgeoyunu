#!/usr/bin/env python3
"""Derinkuyu'ya üç kesit ekler (bir kez çalışır): en üst kattaki son Umay
ağacından (340) sonra, çıkıştan önce. Koridor şablonu: 0-3 kaya, 4-7
yürünen geçit, 8'den aşağısı kaya; kesitler kendi oyuklarını oyar.

1. Karanlık Galeri: ışığı yiyen karanlık bölgede (`x`..`X`) inip çıkan
   dolambaçlı tüneller; ateşböcekleri birer birer söner, gözler (`e`)
   belirir; yolda ateşböceği toplanır, zincirle geri çıkılır.
2. Rüzgâr Bacası: büyük mağara. Taş sütunun altından, alevli bacalı
   (`!`) çıkıntıdan geçilir; rüzgâr akımıyla (`r`) yükselip tepedeki
   çıkışa süzülünür. Düşen öbür akımla yeniden çıkar.
3. Yeraltı Pazarı: direkli salonda devriye gezen Kandilci (`G`),
   gölgeler (`I`); kol yüksek tezgâhın üstünde, sandık (`C`) basamak olur,
   kol kapıyı (`H`) açar.

Sonraki sütunlar kaydırılır: harita (yalnız çıkış). Bölge adları ve
fısıltılar levels.dart'a ayrıca eklenir.
Kullanım: python3 tools/derinkuyu_uzatma.py
"""
import pathlib
import re

AT = 345
N = 220
ROWS = 48


def build() -> list[list[str]]:
    g = [["#"] * N for _ in range(ROWS)]

    def fill(c0, r0, c1, r1, ch="#"):
        for r in range(r0, r1 + 1):
            for c in range(c0, c1 + 1):
                g[r][c] = ch

    def carve(c0, r0, c1, r1):
        fill(c0, r0, c1, r1, ".")

    def put(c, r, ch):
        assert g[r][c] == ".", (c, r, g[r][c], ch)
        g[r][c] = ch

    carve(0, 4, N - 1, 7)  # ana geçit

    # ---------------------------------------------- 1 · Karanlık Galeri
    put(2, 7, "p"); put(4, 7, "9"); put(6, 7, "B")
    # Geçidin altında dolambaç: A (geçit) -> B -> C, zincirle D -> geçit.
    fill(15, 4, 62, 7)               # geçit bu aralıkta kapalı: aşağıdan dolanılır
    carve(12, 8, 14, 9)              # A'dan B'ye iniş
    carve(12, 10, 34, 13)            # B
    carve(30, 14, 34, 15)            # B'den C'ye iniş
    carve(30, 16, 52, 19)            # C
    fill(50, 13, 50, 19, "|")        # C'den D'ye zincir (D'nin tabanının bir üstüne)
    carve(51, 10, 62, 13)            # D
    fill(63, 7, 63, 13, "|")         # D'den geçide zincir
    carve(64, 4, 66, 7)
    # Karanlık bölge, gözler, ateşböcekleri.
    put(13, 9, "x"); put(52, 19, "X")
    put(25, 11, "e"); put(41, 17, "e")
    put(20, 13, "F"); put(37, 19, "F"); put(56, 13, "F")
    put(70, 7, "B")

    # ---------------------------------------------- 2 · Rüzgâr Bacası
    put(77, 7, "K"); put(78, 7, "p"); put(80, 7, "(")
    carve(85, 4, 120, 40)            # mağara; dibi 41
    fill(98, 4, 100, 26)             # ortadaki taş sütun
    fill(88, 8, 89, 40, "r")         # girişin akımı (düşen geri çıkar)
    fill(91, 30, 97, 30)             # bacalı çıkıntı
    put(94, 29, "!")
    put(92, 29, "F")
    fill(116, 6, 117, 40, "r")       # çıkışın akımı (geçide yakın)
    put(110, 40, "F")
    put(113, 10, "F")
    put(124, 7, "B")

    # ---------------------------------------------- 3 · Yeraltı Pazarı
    put(150, 7, "K"); put(151, 7, "p"); put(153, 7, ")")
    carve(155, 1, 205, 7)            # salon
    put(193, 7, "C")
    put(168, 7, "I"); put(169, 7, "I")
    put(180, 7, "G")
    put(188, 7, "I"); put(189, 7, "I")
    fill(196, 4, 200, 7)             # tezgâh (dört kare: yerden çıkılmaz)
    fill(201, 3, 201, 7, "|")        # tezgâhın arkasında kaçış zinciri
    put(198, 3, "L")
    fill(206, 4, 206, 7, "H")
    put(212, 7, "F")
    return g


def main() -> None:
    maps = pathlib.Path("lib/game/maps.dart")
    s = maps.read_text()
    a = s.index("const kMapDerinkuyu ")
    b = s.index("];", a)
    rows = [r.replace("\\$", "$") for r in re.findall(r"'([^']*)'", s[a:b])]
    assert len(rows) == ROWS and len(rows[0]) == 362, (len(rows), len(rows[0]))
    for r in range(ROWS):
        assert rows[r][AT] == ("." if 4 <= r <= 7 else "#"), (r, rows[r][AT])
    g = build()
    new = [rows[r][:AT] + "".join(g[r]) + rows[r][AT:] for r in range(ROWS)]
    head = s[a:s.index("[", a) + 1]
    s = s[:a] + head + "\n" + "".join(
        f"  '{r.replace('$', chr(92) + '$')}',\n" for r in new) + s[b:]
    maps.write_text(s)
    for r in range(0, 42):
        print(f"{r:2d}", new[r][AT - 4:AT + N + 6])


if __name__ == "__main__":
    main()
