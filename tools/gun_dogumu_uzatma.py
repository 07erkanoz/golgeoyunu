#!/usr/bin/env python3
"""Gün Doğumu'na üç kesit ekler (bir kez çalışır): Düşmüş Başlar'ın
kapısından (258) sonra, Güneşin Doğduğu Yer'den önce.

1. Güneş Aynaları: doğan güneşin huzmesi (`j`) aynayla (`m`, ↑ ile döner)
   ışık kilidine (`t`) çevrilir, kapı açılır. Önce tek ayna ve kilit
   karşıda (öğret); sonra ayna yüksek bir taşın üstünde, oraya sandığı
   basamak yapıp çıkılır (birleştir: sandık hem basamak).
2. Gözcülerin Yolu: havadaki iki çıkıntıda iki Gözcü aradaki yolu sırayla
   süpürür; gölgeler (`I`), çöken kaya (`O`) üstünden geçilen yarık,
   ateşböcekleri (ışığı kilitler).
3. Sarsılan Yamaç: depremde basamak basamak sırta tırmanış, sırtta Umay
   ağacı, öbür yanda çöken kayalarla iniş.

Sonraki sütunlar kaydırılır: harita, bölüm tanımındaki manzara ve fısıltı
planındaki ağaç sütunları (bu betikle). Bölge adları ve fısıltılar
levels.dart'a elle eklenir.
Kullanım: python3 tools/gun_dogumu_uzatma.py
"""
import pathlib
import re

AT = 261
N = 250
ROWS = 26
FLOOR = 20  # ilk katı satır; yürünen satır 19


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

    def gate(c):
        fill(c, 2, c, 13, "#")
        fill(c, 14, c, 19, "H")

    # ---------------------------------------------- 1 · Güneş Aynaları
    put(2, 19, "K"); put(3, 19, "p"); put(5, 19, "9"); put(7, 19, "F")
    put(9, 19, "B")
    # Öğret: huzme aynaya iner; ayna `/` iken sola, döndürülünce sağa,
    # kilide gider.
    put(20, 4, "j"); put(20, 19, "m"); put(31, 19, "t")
    gate(35)
    # Birleştir: ayna yüksek taşın üstünde; sandık basamak olur.
    put(40, 19, "B")
    put(44, 19, "C")
    fill(52, 16, 58, 19)
    # Taşın sağ yüzünde zincir: ayna çevrilmeden inen geri tırmanır
    # (taşla kapı arasında sıkışmasın).
    fill(59, 16, 59, 19, "|")
    put(55, 3, "j"); put(55, 15, "m")
    # Taşın üstünde alçak korkuluk: ayna başta sola bakarken huzme burada
    # kesilir (öğret kesimini boydan boya geçmesin).
    put(53, 15, "#")
    # Kilit havada: huzme ona taşın hizasından varır.
    put(72, 15, "t")
    put(64, 19, "F")
    gate(78)
    put(84, 19, "B")

    # ---------------------------------------------- 2 · Gözcülerin Yolu
    put(92, 19, "K"); put(93, 19, "p"); put(95, 19, "("); put(97, 19, "F")
    put(99, 19, "F"); put(101, 19, "B")
    # İki Gözcü havadaki çıkıntılarda, aradaki yolu sırayla süpürür.
    # Zeminden beş kare yüksekte: ışıkları aradaki yolun çoğunu tarar.
    fill(116, 15, 119, 15); put(118, 14, "g")
    fill(140, 15, 143, 15); put(141, 14, "g")
    put(112, 19, "I"); put(124, 19, "I"); put(136, 19, "I")
    put(148, 19, "I")
    # Yarık: çöken kaya üstünden geçilir (dipte diken).
    fill(128, FLOOR, 132, ROWS - 1, ".")
    fill(128, ROWS - 1, 132, ROWS - 1, "^")
    g[FLOOR][130] = "O"
    put(155, 19, "F"); put(162, 19, "B")

    # ---------------------------------------------- 3 · Sarsılan Yamaç
    put(172, 19, "K"); put(173, 19, "p"); put(175, 19, ")")
    # Aralıksız basamaklar (arasına düşülüp sıkışılmasın).
    fill(180, 17, 187, 19)
    fill(188, 15, 194, 19)
    fill(195, 13, 201, 19)
    # Sırt.
    fill(202, 11, 216, 19)
    put(206, 10, "K"); put(209, 10, "F"); put(212, 10, "B")
    # Sırtın üstünde gevşek kayalar (depremde düşer).
    put(204, 4, "%"); put(210, 3, "%"); put(214, 4, "%")
    # İniş: yarığın üstünde çöken kayalar.
    fill(217, FLOOR, 240, ROWS - 1, ".")
    fill(217, ROWS - 1, 240, ROWS - 1, "^")
    fill(217, 12, 240, 19, ".")
    for c, r in [(220, 13), (224, 15), (228, 16), (232, 17), (236, 18)]:
        g[r][c] = "O"
    put(246, 19, "B")
    return g


def main() -> None:
    maps = pathlib.Path("lib/game/maps.dart")
    s = maps.read_text()
    a = s.index("const kMapGunDogumu ")
    b = s.index("];", a)
    rows = [r.replace("\\$", "$") for r in re.findall(r"'([^']*)'", s[a:b])]
    assert len(rows) == ROWS and len(rows[0]) == 350, (len(rows), len(rows[0]))
    # Ekleme yeri boş zemin olmalı (kapıdan sonra, Umay ağacından önce).
    for r in range(ROWS):
        assert rows[r][AT] == ("#" if r >= FLOOR else "."), (r, rows[r][AT])
    g = build()
    new = [rows[r][:AT] + "".join(g[r]) + rows[r][AT:] for r in range(ROWS)]
    head = s[a:s.index("[", a) + 1]
    s = s[:a] + head + "\n" + "".join(
        f"  '{r.replace('$', chr(92) + '$')}',\n" for r in new) + s[b:]
    maps.write_text(s)

    # Manzara anı (güneşin doğuşu) kaydırılır.
    lv = pathlib.Path("lib/game/levels.dart")
    t = lv.read_text()
    old = "vistas: [(330, 13, 'sunrise')],"
    assert old in t
    lv.write_text(t.replace(old, f"vistas: [({330 + N}, 13, 'sunrise')],"))

    for r in range(0, ROWS):
        print(f"{r:2d}", new[r][AT - 4:AT + N + 6])


if __name__ == "__main__":
    main()
